import 'dart:async';
import 'dart:ui'; // For BackdropFilter
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../config/app_theme.dart';
import '../models/chapter.dart';
import '../models/progress.dart';
import '../providers/progress_provider.dart';

class Debouncer {
  final Duration delay;
  Timer? _timer;

  Debouncer({required this.delay});

  void call(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() {
    _timer?.cancel();
  }
}

class VideoPlayerScreen extends StatefulWidget {
  final Video video;
  final int chapterId;
  final String userId;
  final int? resumeAt;

  const VideoPlayerScreen({
    super.key,
    required this.video,
    required this.chapterId,
    required this.userId,
    this.resumeAt,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with WidgetsBindingObserver {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  YoutubePlayerController? _youtubeController;
  Timer? _progressTimer;
  bool _isInitialized = false;
  String? _error;
  bool _isYouTube = false;
  late Debouncer _saveDebouncer;
  bool _isSaving = false;
  int _lastSavedPosition = -1;
  bool _isSavingBeforeExit = false;

  @override
  void initState() {
    super.initState();
    // Force dark status bar for cinema mode
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    _saveDebouncer = Debouncer(delay: const Duration(seconds: 3));
    WidgetsBinding.instance.addObserver(this);
    _initializePlayer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _saveProgressImmediately();
    }
  }

  bool _isYouTubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  String? _extractYouTubeId(String url) {
    final regExp = RegExp(
      r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
      caseSensitive: false,
    );
    final match = regExp.firstMatch(url);
    return match?.group(1);
  }

  Future<void> _initializePlayer() async {
    try {
      final videoUrl = widget.video.videoUrl;
      _isYouTube = _isYouTubeUrl(videoUrl);

      if (_isYouTube) {
        final videoId = _extractYouTubeId(videoUrl);
        if (videoId == null) throw Exception('Invalid YouTube URL');

        _youtubeController = YoutubePlayerController.fromVideoId(
          videoId: videoId,
          autoPlay: false,
          params: const YoutubePlayerParams(
            mute: false,
            showControls: true,
            showFullscreenButton: true,
            loop: false,
          ),
        );

        if (widget.resumeAt != null && widget.resumeAt! > 0) {
          _youtubeController!.seekTo(seconds: widget.resumeAt!.toDouble());
        }
        _startProgressTracking();
      } else {
        String processedUrl = videoUrl;
        if (videoUrl.contains('localhost') || videoUrl.contains('127.0.0.1')) {
          processedUrl = videoUrl
              .replaceAll('localhost', '192.168.29.25')
              .replaceAll('127.0.0.1', '192.168.29.25');
        }

        _videoPlayerController = VideoPlayerController.networkUrl(
          Uri.parse(processedUrl),
        );

        await _videoPlayerController!.initialize();

        if (widget.resumeAt != null && widget.resumeAt! > 0) {
          await _videoPlayerController!.seekTo(
            Duration(seconds: widget.resumeAt!),
          );
          _lastSavedPosition = widget.resumeAt!;
        }

        _chewieController = ChewieController(
          videoPlayerController: _videoPlayerController!,
          autoPlay: true,
          looping: false,
          aspectRatio: _videoPlayerController!.value.aspectRatio,
          autoInitialize: true,
          materialProgressColors: ChewieProgressColors(
            playedColor: AppTheme.primaryColor,
            handleColor: Colors.white,
            backgroundColor: Colors.white24,
            bufferedColor: Colors.white54,
          ),
          placeholder: Container(color: Colors.black),
          errorBuilder: (context, errorMessage) => _buildErrorWidget(),
        );

        _startProgressTracking();
      }

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    }
  }

  void _startProgressTracking() {
    _progressTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_isYouTube) {
        _saveProgressDebounced();
      } else {
        if (_videoPlayerController?.value.isPlaying ?? false) {
          _saveProgressDebounced();
        }
      }
    });
  }

  void _saveProgressDebounced() {
    _saveDebouncer(() {
      _saveProgress();
    });
  }

  Future<void> _saveProgressImmediately() async {
    _saveDebouncer._timer?.cancel();
    await _saveProgress();
  }

  Future<void> _saveProgress() async {
    if (_isSaving) return;

    int position = 0;
    int duration = 0;

    if (_isYouTube && _youtubeController != null) {
      try {
        final currentTime = await _youtubeController!.currentTime;
        final videoDuration = await _youtubeController!.duration;
        position = currentTime.toInt();
        duration = videoDuration.toInt();
      } catch (e) {
        return;
      }
    } else if (_videoPlayerController != null) {
      if (!_videoPlayerController!.value.isInitialized) return;
      position = _videoPlayerController!.value.position.inSeconds;
      duration = _videoPlayerController!.value.duration.inSeconds;
    } else {
      return;
    }

    if (position == 0) return;
    if ((position - _lastSavedPosition).abs() < 2 && !_isSaving) return;

    final isCompleted = position >= duration - 5;

    if (!mounted) return;

    _isSaving = true;
    _lastSavedPosition = position;

    try {
      final progressProvider = context.read<ProgressProvider>();
      await progressProvider.saveProgress(
        userId: widget.userId,
        chapterId: widget.chapterId,
        contentType: ContentType.video,
        videoTimestamp: position,
        isCompleted: isCompleted,
        updateLocalState: true,
      );
    } catch (e) {
      _lastSavedPosition = -1;
    } finally {
      _isSaving = false;
    }
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    _progressTimer?.cancel();
    _saveDebouncer.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _saveProgressImmediately();
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    _youtubeController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) async {
        if (!didPop) {
          setState(() => _isSavingBeforeExit = true);
          await _saveProgressImmediately();
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF121212),
        body: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Main Video Area
                Expanded(
                  flex: 3,
                  child: Container(
                    color: Colors.black,
                    child: Center(
                      child: _buildVideoContent(),
                    ),
                  ),
                ),

                // 2. Info Section
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Color(0xFF121212),
                      border: Border(
                        top: BorderSide(color: Colors.white12, width: 1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                    color:
                                        AppTheme.primaryColor.withOpacity(0.5)),
                              ),
                              child: Text(
                                'CHAPTER ${widget.chapterId}',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const Spacer(),
                            if (_isInitialized)
                              const Icon(Icons.cast,
                                  color: Colors.grey, size: 20),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.video.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 500.ms)
                            .slideY(begin: 0.2, end: 0),
                        const SizedBox(height: 8),
                        const Text(
                          'Now Playing',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // 3. Floating Custom App Bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white),
                          onPressed: () => Navigator.maybePop(context),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 4. Loading State
            if (!_isInitialized && _error == null)
              Container(
                color: Colors.black,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),

            // 5. Saving Overlay
            if (_isSavingBeforeExit)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    color: Colors.black.withOpacity(0.5),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryColor,
                              strokeWidth: 3,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Saving your progress...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.5,
                            ),
                          ).animate().fadeIn(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// FIXED METHOD: Prevents Null Operator Error
  Widget _buildVideoContent() {
    if (_error != null) return _buildErrorWidget();

    // Safety Check: If not initialized, return a placeholder.
    // This prevents the 'null check operator used on a null value' crash.
    if (!_isInitialized) {
      return Container(color: Colors.black);
    }

    if (_isYouTube) {
      if (_youtubeController == null) return Container(color: Colors.black);
      return YoutubePlayer(
        controller: _youtubeController!,
        aspectRatio: 16 / 9,
      );
    } else {
      if (_chewieController == null) return Container(color: Colors.black);
      return Chewie(controller: _chewieController!);
    }
  }

  Widget _buildErrorWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline,
            size: 48, color: Colors.white.withOpacity(0.5)),
        const SizedBox(height: 16),
        Text(
          'Video Unavailable',
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            _error ?? 'Unknown error occurred',
            style:
                TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white30),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text('Go Back'),
        ),
      ],
    );
  }
}
