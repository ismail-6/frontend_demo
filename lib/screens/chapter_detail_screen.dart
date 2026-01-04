import 'dart:ui'; // Added for ImageFilter (Glassmorphism)
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../models/chapter.dart';
import '../models/progress.dart';
import '../providers/auth_provider.dart';
import '../providers/chapter_provider.dart';
import '../providers/progress_provider.dart';
import '../services/api_service.dart';
import 'video_player_screen.dart';
import 'quiz_screen.dart';

class ChapterDetailScreen extends StatefulWidget {
  final int chapterId;
  final UserProgressSummary? resumeProgress;

  const ChapterDetailScreen({
    super.key,
    required this.chapterId,
    this.resumeProgress,
  });

  @override
  State<ChapterDetailScreen> createState() => _ChapterDetailScreenState();
}

class _ChapterDetailScreenState extends State<ChapterDetailScreen> {
  Chapter? _chapter;
  bool _isLoading = true;
  String? _error;
  List<Progress>? _chapterProgress;

  @override
  void initState() {
    super.initState();
    _loadChapterContent();
  }

  Future<void> _loadChapterContent() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final chapterProvider = context.read<ChapterProvider>();
      final authProvider = context.read<AuthProvider>();
      final apiService = context.read<ApiService>();

      final results = await Future.wait([
        chapterProvider.getChapterContent(widget.chapterId),
        apiService.getChapterProgress(
          authProvider.user!.userId,
          widget.chapterId,
        ),
      ]);

      final chapter = results[0] as Chapter;
      final progress = results[1] as List<Progress>;

      if (mounted) {
        setState(() {
          _chapter = chapter;
          _chapterProgress = progress;
          _isLoading = false;
        });

        debugPrint('📊 Chapter and progress loaded together');
        if (widget.resumeProgress != null &&
            widget.resumeProgress!.hasProgress) {
          _handleResume();
        }
      }
    } catch (e) {
      debugPrint('❌ Error loading chapter content: $e');
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _handleResume() {
    final progress = widget.resumeProgress;
    if (progress == null || !progress.hasProgress) return;

    final contentType = progress.contentType;

    if (contentType == ContentType.video && _chapter?.video != null) {
      _navigateToVideo(resumeAt: progress.lastVideoTime);
    } else if (contentType == ContentType.quiz &&
        _chapter?.quizQuestions != null) {
      _navigateToQuiz(resumeAt: progress.lastQuizQuestion);
    }
  }

  Future<void> _navigateToVideo({int? resumeAt}) async {
    if (_chapter?.video == null) return;

    final authProvider = context.read<AuthProvider>();
    int? finalResumeAt = resumeAt;

    if (finalResumeAt == null &&
        _chapterProgress != null &&
        _chapterProgress!.isNotEmpty) {
      try {
        final videoProgress = _chapterProgress!.firstWhere(
          (p) => p.contentType == ContentType.video,
          orElse: () => Progress(
            id: 0,
            userId: authProvider.user!.userId,
            chapterId: widget.chapterId,
            contentType: ContentType.video,
            isCompleted: false,
            lastUpdated: DateTime.now(),
          ),
        );

        if (videoProgress.id != 0 &&
            videoProgress.videoTimestamp != null &&
            videoProgress.videoTimestamp! > 0) {
          finalResumeAt = videoProgress.videoTimestamp;
        }
      } catch (e) {
        debugPrint('⚠️ Error finding video progress: $e');
      }
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          video: _chapter!.video!,
          chapterId: widget.chapterId,
          userId: authProvider.user!.userId,
          resumeAt: finalResumeAt,
        ),
      ),
    );

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    await _reloadProgress();
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _reloadProgress() async {
    try {
      final authProvider = context.read<AuthProvider>();
      final apiService = context.read<ApiService>();

      final progress = await apiService.getChapterProgress(
        authProvider.user!.userId,
        widget.chapterId,
      );

      if (mounted) {
        setState(() {
          _chapterProgress = progress;
        });
      }
    } catch (e) {
      debugPrint('❌ Failed to reload progress: $e');
    }
  }

  Future<void> _navigateToQuiz({int? resumeAt}) async {
    if (_chapter?.quizQuestions == null || _chapter!.quizQuestions!.isEmpty) {
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final apiService = context.read<ApiService>();

    // Fetch quiz with user's answer history
    final quizWithHistory = await apiService.getQuizWithHistory(
      authProvider.user!.userId,
      widget.chapterId,
    );

    // If resumeAt is not provided, find the first unanswered question
    int startIndex = resumeAt ?? 0;
    if (resumeAt == null && quizWithHistory != null) {
      // Find first unanswered question
      for (int i = 0; i < quizWithHistory.questions.length; i++) {
        if (!quizWithHistory.questions[i].hasAnswered) {
          startIndex = i;
          debugPrint('ℹ️  Resuming from question ${i + 1} (first unanswered)');
          break;
        }
      }
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          questions: _chapter!.quizQuestions!,
          chapterId: widget.chapterId,
          userId: authProvider.user!.userId,
          resumeAt: startIndex,
          questionsWithHistory: quizWithHistory?.questions,
        ),
      ),
    );
  }

  String _getVideoSubtitle() {
    if (_chapter?.video == null) return '';

    if (_chapterProgress != null && _chapterProgress!.isNotEmpty) {
      try {
        final authProvider = context.read<AuthProvider>();
        final videoProgress = _chapterProgress!.firstWhere(
          (p) => p.contentType == ContentType.video,
          orElse: () => Progress(
            id: 0,
            userId: authProvider.user!.userId,
            chapterId: widget.chapterId,
            contentType: ContentType.video,
            isCompleted: false,
            lastUpdated: DateTime.now(),
          ),
        );

        if (videoProgress.id != 0 &&
            videoProgress.videoTimestamp != null &&
            videoProgress.videoTimestamp! > 0) {
          final savedMinutes = videoProgress.videoTimestamp! ~/ 60;
          final savedSeconds = videoProgress.videoTimestamp! % 60;
          return 'Resume at $savedMinutes:${savedSeconds.toString().padLeft(2, '0')}';
        }
      } catch (e) {
        debugPrint('⚠️ Error getting video subtitle: $e');
      }
    }

    return 'Start from beginning';
  }

  @override
  Widget build(BuildContext context) {
    // 1. Loading State
    if (_isLoading && _chapter == null) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.primaryColor),
              const SizedBox(height: 16),
              Text('Loading content...',
                  style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ),
      );
    }

    // 2. Error State
    if (_error != null || _chapter == null) {
      return Scaffold(
        appBar: AppBar(elevation: 0, backgroundColor: Colors.transparent),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_off_rounded,
                    size: 48,
                    color: AppTheme.errorColor,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Oops!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  _error ?? 'Failed to load chapter content',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: _loadChapterContent,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 3. Main Content
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light grey background
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Stylish App Bar
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppTheme.primaryColor,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  title: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.3), width: 1),
                        ),
                        child: Text(
                          'CHAPTER ${widget.chapterId}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _chapter!.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                        ),
                      ),
                      // Decorative circles
                      Positioned(
                        top: -100,
                        right: -50,
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.white.withOpacity(0.2),
                                Colors.white.withOpacity(0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -50,
                        left: -30,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.05),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description Section
                      if (_chapter!.description.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Overview',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[800],
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _chapter!.description,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    color: Colors.grey[600],
                                    height: 1.5,
                                  ),
                            ),
                          ],
                        )
                            .animate()
                            .fadeIn(duration: 400.ms)
                            .slideY(begin: 0.2, end: 0),

                      const SizedBox(height: 32),

                      // Learning Content Header
                      Row(
                        children: [
                          Icon(Icons.layers_outlined,
                              size: 20, color: AppTheme.primaryColor),
                          const SizedBox(width: 8),
                          Text(
                            'Learning Materials',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[800],
                                ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 100.ms),

                      const SizedBox(height: 16),

                      // Video Section
                      if (_chapter!.video != null) ...[
                        _buildBeautifulCard(
                          context: context,
                          icon: Icons.play_arrow_rounded,
                          iconColor: AppTheme.primaryColor,
                          iconBgColor: AppTheme.primaryColor.withOpacity(0.1),
                          title: 'Video Lesson',
                          mainText: _chapter!.video!.title,
                          subText: _getVideoSubtitle(),
                          onTap: () => _navigateToVideo(),
                          isHighlighted: _getVideoSubtitle().contains('Resume'),
                          delay: 200,
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Quiz Section
                      if (_chapter!.quizQuestions != null &&
                          _chapter!.quizQuestions!.isNotEmpty) ...[
                        _buildBeautifulCard(
                          context: context,
                          icon: Icons.quiz_outlined,
                          iconColor: AppTheme.secondaryColor,
                          iconBgColor: AppTheme.secondaryColor.withOpacity(0.1),
                          title: 'Chapter Quiz',
                          mainText: 'Test your knowledge',
                          subText:
                              '${_chapter!.quizQuestions!.length} Questions',
                          onTap: () => _navigateToQuiz(),
                          isHighlighted: false,
                          delay: 300,
                        ),
                      ],

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Glassmorphic Loading Overlay
          if (_isLoading && _chapter != null)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                child: Container(
                  color: Colors.black.withOpacity(0.2),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Saving progress...',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBeautifulCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String mainText,
    required String subText,
    required VoidCallback onTap,
    required bool isHighlighted,
    required int delay,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Icon Box
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, size: 30, color: iconColor),
                ),
                const SizedBox(width: 16),

                // Texts
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: iconColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mainText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: isHighlighted
                            ? BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(4),
                              )
                            : null,
                        child: Text(
                          subText,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isHighlighted
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isHighlighted
                                ? Colors.green[700]
                                : Colors.grey[500],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow/Action Button
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[100]!),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay))
        .slideX(begin: 0.1, end: 0);
  }
}
