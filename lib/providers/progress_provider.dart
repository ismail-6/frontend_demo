import 'package:flutter/material.dart';
import '../models/progress.dart';
import '../services/api_service.dart';

class ProgressProvider with ChangeNotifier {
  final ApiService _apiService;

  UserProgressSummary? _userProgress;
  bool _isLoading = false;
  String? _error;

  ProgressProvider(this._apiService);

  UserProgressSummary? get userProgress => _userProgress;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasProgress => _userProgress?.hasProgress ?? false;

  Future<void> loadUserProgress(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userProgress = await _apiService.getUserProgress(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      _userProgress = UserProgressSummary(hasProgress: false);
      notifyListeners();
    }
  }

  Future<bool> saveProgress({
    required String userId,
    required int chapterId,
    required ContentType contentType,
    int? videoTimestamp,
    int? quizQuestionIndex,
    bool isCompleted = false,
    bool updateLocalState = true,
  }) async {
    try {
      final progress = await _apiService.saveProgress(
        userId: userId,
        chapterId: chapterId,
        contentType: contentType,
        videoTimestamp: videoTimestamp,
        quizQuestionIndex: quizQuestionIndex,
        isCompleted: isCompleted,
      );

      // Update local state without reloading from server (more efficient)
      if (updateLocalState && _userProgress != null) {
        _userProgress = UserProgressSummary(
          hasProgress: true,
          lastChapterId: progress.chapterId,
          lastContentType: progress.contentType.toJson(),
          lastVideoTime: progress.videoTimestamp,
          lastQuizQuestion: progress.quizQuestionIndex,
          chapterTitle: _userProgress!.chapterTitle,
          lastUpdated: progress.lastUpdated,
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> resetProgress(String userId) async {
    try {
      await _apiService.resetProgress(userId);
      _userProgress = UserProgressSummary(hasProgress: false);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
