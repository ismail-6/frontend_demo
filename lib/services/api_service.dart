import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/user.dart';
import '../models/chapter.dart';
import '../models/progress.dart';
import '../models/quiz_answer.dart';

class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  // Helper method to handle API responses
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      throw Exception('API Error: ${response.statusCode} - ${response.body}');
    }
  }

  // Auth APIs
  Future<User> login(String userId) async {
    try {
      final response = await _client.post(
        Uri.parse(ApiConfig.loginEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );

      final data = _handleResponse(response);
      if (data['success'] == true && data['user'] != null) {
        return User.fromJson(data['user']);
      } else {
        throw Exception(data['message'] ?? 'Login failed');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<void> logout() async {
    try {
      final response = await _client.post(
        Uri.parse(ApiConfig.logoutEndpoint),
        headers: {'Content-Type': 'application/json'},
      );
      _handleResponse(response);
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  Future<User> getUser(String userId) async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.getUserEndpoint(userId)),
      );

      final data = _handleResponse(response);
      if (data['success'] == true && data['user'] != null) {
        return User.fromJson(data['user']);
      } else {
        throw Exception(data['message'] ?? 'User not found');
      }
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // Chapter APIs
  Future<List<Chapter>> getChapters() async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.chaptersEndpoint),
      );

      final data = _handleResponse(response);
      if (data['success'] == true && data['chapters'] != null) {
        return (data['chapters'] as List)
            .map((c) => Chapter.fromJson(c))
            .toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to get chapters');
      }
    } catch (e) {
      throw Exception('Failed to get chapters: $e');
    }
  }

  Future<Chapter> getChapter(int id) async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.getChapterEndpoint(id)),
      );

      final data = _handleResponse(response);
      if (data['success'] == true && data['chapter'] != null) {
        return Chapter.fromJson(data['chapter']);
      } else {
        throw Exception(data['message'] ?? 'Failed to get chapter');
      }
    } catch (e) {
      throw Exception('Failed to get chapter: $e');
    }
  }

  Future<Video> getChapterVideo(int chapterId) async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.getChapterVideoEndpoint(chapterId)),
      );

      final data = _handleResponse(response);
      if (data['success'] == true && data['video'] != null) {
        return Video.fromJson(data['video']);
      } else {
        throw Exception(data['message'] ?? 'Failed to get video');
      }
    } catch (e) {
      throw Exception('Failed to get video: $e');
    }
  }

  Future<List<QuizQuestion>> getChapterQuiz(int chapterId) async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.getChapterQuizEndpoint(chapterId)),
      );

      final data = _handleResponse(response);
      if (data['success'] == true && data['questions'] != null) {
        return (data['questions'] as List)
            .map((q) => QuizQuestion.fromJson(q))
            .toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to get quiz');
      }
    } catch (e) {
      throw Exception('Failed to get quiz: $e');
    }
  }

  Future<Chapter> getChapterContent(int chapterId) async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.getChapterContentEndpoint(chapterId)),
      );

      final data = _handleResponse(response);
      if (data['success'] == true && data['chapter'] != null) {
        return Chapter.fromJson(data['chapter']);
      } else {
        throw Exception(data['message'] ?? 'Failed to get chapter content');
      }
    } catch (e) {
      throw Exception('Failed to get chapter content: $e');
    }
  }

  // Progress APIs
  Future<Progress> saveProgress({
    required String userId,
    required int chapterId,
    required ContentType contentType,
    int? videoTimestamp,
    int? quizQuestionIndex,
    bool isCompleted = false,
  }) async {
    try {
      final body = {
        'user_id': userId,
        'chapter_id': chapterId,
        'content_type': contentType.toJson(),
        if (videoTimestamp != null) 'video_timestamp': videoTimestamp,
        if (quizQuestionIndex != null) 'quiz_question_index': quizQuestionIndex,
        'is_completed': isCompleted,
      };

      print('📤 API Request: POST ${ApiConfig.progressEndpoint}');
      print('📦 Request Body: ${json.encode(body)}');

      final response = await _client.post(
        Uri.parse(ApiConfig.progressEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      print('📥 API Response Status: ${response.statusCode}');
      print('📥 API Response Body: ${response.body}');

      final data = _handleResponse(response);
      if (data['success'] == true && data['progress'] != null) {
        final progress = Progress.fromJson(data['progress']);
        print('✅ Progress saved to backend: id=${progress.id}, timestamp=${progress.videoTimestamp}');
        return progress;
      } else {
        throw Exception(data['message'] ?? 'Failed to save progress');
      }
    } catch (e) {
      print('❌ API Error in saveProgress: $e');
      throw Exception('Failed to save progress: $e');
    }
  }

  Future<UserProgressSummary?> getUserProgress(String userId) async {
    try {
      final url = ApiConfig.getUserProgressEndpoint(userId);
      print('📤 API Request: GET $url');

      final response = await _client.get(
        Uri.parse(url),
      );

      print('📥 getUserProgress Response: ${response.statusCode} - ${response.body}');

      final data = _handleResponse(response);
      if (data['success'] == true) {
        if (data['progress'] != null) {
          final summary = UserProgressSummary.fromJson(data['progress']);
          print('✅ User progress loaded: chapter=${summary.lastChapterId}, video_time=${summary.lastVideoTime}s');
          return summary;
        } else {
          print('ℹ️  No progress found for user');
          return UserProgressSummary(hasProgress: false);
        }
      } else {
        return UserProgressSummary(hasProgress: false);
      }
    } catch (e) {
      print('❌ Error in getUserProgress: $e');
      // Return no progress on error
      return UserProgressSummary(hasProgress: false);
    }
  }

  Future<List<Progress>> getAllUserProgress(String userId) async {
    try {
      final response = await _client.get(
        Uri.parse(ApiConfig.getAllUserProgressEndpoint(userId)),
      );

      final data = _handleResponse(response);
      if (data['success'] == true && data['progress'] != null) {
        return (data['progress'] as List)
            .map((p) => Progress.fromJson(p))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<List<Progress>> getChapterProgress(String userId, int chapterId) async {
    try {
      final url = ApiConfig.getChapterProgressEndpoint(userId, chapterId);
      print('📤 API Request: GET $url');

      final response = await _client.get(
        Uri.parse(url),
        headers: {
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      );

      print('📥 getChapterProgress Response: ${response.statusCode} - ${response.body}');

      final data = _handleResponse(response);
      if (data['success'] == true && data['progress'] != null) {
        final progressList = (data['progress'] as List)
            .map((p) => Progress.fromJson(p))
            .toList();
        print('✅ Chapter progress loaded: ${progressList.length} records');
        for (var p in progressList) {
          print('   - ${p.contentType.name}: timestamp=${p.videoTimestamp}s, completed=${p.isCompleted}');
        }
        return progressList;
      } else {
        print('ℹ️  No progress found for chapter $chapterId');
        return [];
      }
    } catch (e) {
      print('❌ Error in getChapterProgress: $e');
      return [];
    }
  }

  Future<void> resetProgress(String userId) async {
    try {
      final response = await _client.delete(
        Uri.parse(ApiConfig.resetProgressEndpoint(userId)),
      );
      _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to reset progress: $e');
    }
  }

  // Quiz Answer APIs
  Future<Map<String, dynamic>> submitQuizAnswer({
    required String userId,
    required int chapterId,
    required int quizQuestionId,
    required String userAnswer,
  }) async {
    try {
      final body = {
        'user_id': userId,
        'chapter_id': chapterId,
        'quiz_question_id': quizQuestionId,
        'user_answer': userAnswer,
      };

      print('📤 Submitting quiz answer: question=$quizQuestionId, answer=$userAnswer');

      final response = await _client.post(
        Uri.parse(ApiConfig.submitQuizAnswerEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      final data = _handleResponse(response);
      if (data['success'] == true) {
        print('✅ Answer submitted: correct=${data['is_correct']}');
        return {
          'is_correct': data['is_correct'] as bool,
          'correct_answer': data['correct_answer'] as String,
          'answer': QuizAnswer.fromJson(data['answer']),
        };
      } else {
        throw Exception(data['message'] ?? 'Failed to submit answer');
      }
    } catch (e) {
      print('❌ Error submitting quiz answer: $e');
      throw Exception('Failed to submit answer: $e');
    }
  }

  Future<List<QuizAnswerWithDetails>> getQuizHistory(String userId, int chapterId) async {
    try {
      final url = ApiConfig.getQuizHistoryEndpoint(userId, chapterId);
      print('📤 Fetching quiz history: $url');

      final response = await _client.get(Uri.parse(url));

      final data = _handleResponse(response);
      if (data['success'] == true && data['answers'] != null) {
        final answers = (data['answers'] as List)
            .map((a) => QuizAnswerWithDetails.fromJson(a))
            .toList();
        print('✅ Quiz history loaded: ${answers.length} answers');
        return answers;
      } else {
        return [];
      }
    } catch (e) {
      print('❌ Error fetching quiz history: $e');
      return [];
    }
  }

  Future<List<QuizAnswerWithDetails>> getAllQuizHistory(String userId) async {
    try {
      final url = ApiConfig.getAllQuizHistoryEndpoint(userId);
      final response = await _client.get(Uri.parse(url));

      final data = _handleResponse(response);
      if (data['success'] == true && data['answers'] != null) {
        return (data['answers'] as List)
            .map((a) => QuizAnswerWithDetails.fromJson(a))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<List<QuizHistorySummary>> getQuizScores(String userId) async {
    try {
      final url = ApiConfig.getQuizScoreEndpoint(userId);
      print('📤 Fetching quiz scores: $url');

      final response = await _client.get(Uri.parse(url));

      final data = _handleResponse(response);
      if (data['success'] == true && data['scores'] != null) {
        final scores = (data['scores'] as List)
            .map((s) => QuizHistorySummary.fromJson(s))
            .toList();
        print('✅ Quiz scores loaded: ${scores.length} chapters');
        return scores;
      } else {
        return [];
      }
    } catch (e) {
      print('❌ Error fetching quiz scores: $e');
      return [];
    }
  }

  Future<int> getNextUnansweredQuestionIndex(String userId, int chapterId, List<QuizQuestion> questions) async {
    try {
      final history = await getQuizHistory(userId, chapterId);

      if (history.isEmpty) {
        print('ℹ️  No quiz history found - starting from question 0');
        return 0;
      }

      // Get set of answered question IDs
      final answeredQuestionIds = history.map((h) => h.quizQuestionId).toSet();

      // Find the first unanswered question
      for (int i = 0; i < questions.length; i++) {
        if (!answeredQuestionIds.contains(questions[i].id)) {
          print('ℹ️  Resuming from question $i (first unanswered)');
          return i;
        }
      }

      // All questions answered - start from beginning
      print('ℹ️  All questions answered - restarting from question 0');
      return 0;
    } catch (e) {
      print('❌ Error finding next question: $e');
      return 0;
    }
  }

  Future<void> clearQuizHistory(String userId, {int? chapterId}) async {
    try {
      String url = ApiConfig.clearQuizHistoryEndpoint(userId);
      if (chapterId != null) {
        url += '?chapter_id=$chapterId';
      }

      final response = await _client.delete(Uri.parse(url));
      _handleResponse(response);
    } catch (e) {
      throw Exception('Failed to clear quiz history: $e');
    }
  }

  Future<ChapterQuizWithProgress?> getQuizWithHistory(String userId, int chapterId) async {
    try {
      final url = ApiConfig.getQuizWithHistoryEndpoint(chapterId, userId);
      print('📤 Fetching quiz with history: $url');

      final response = await _client.get(Uri.parse(url));

      final data = _handleResponse(response);
      if (data['success'] == true && data['quiz'] != null) {
        final quiz = ChapterQuizWithProgress.fromJson(data['quiz']);
        print('✅ Quiz with history loaded: ${quiz.questionsAnswered}/${quiz.totalQuestions} answered');
        return quiz;
      } else {
        return null;
      }
    } catch (e) {
      print('❌ Error fetching quiz with history: $e');
      return null;
    }
  }

  void dispose() {
    _client.close();
  }
}
