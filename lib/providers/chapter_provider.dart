import 'package:flutter/material.dart';
import '../models/chapter.dart';
import '../services/api_service.dart';

class ChapterProvider with ChangeNotifier {
  final ApiService _apiService;

  List<Chapter> _chapters = [];
  bool _isLoading = false;
  String? _error;

  ChapterProvider(this._apiService);

  List<Chapter> get chapters => _chapters;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadChapters() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _chapters = await _apiService.getChapters();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Chapter?> getChapterContent(int chapterId) async {
    try {
      return await _apiService.getChapterContent(chapterId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<Video?> getChapterVideo(int chapterId) async {
    try {
      return await _apiService.getChapterVideo(chapterId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<List<QuizQuestion>?> getChapterQuiz(int chapterId) async {
    try {
      return await _apiService.getChapterQuiz(chapterId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
