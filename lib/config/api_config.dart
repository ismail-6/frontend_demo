class ApiConfig {
  // Base URL - Production Backend on Cloud Run
  static const String baseUrl = 'https://demo-backend-178486548892.europe-west1.run.app';

  // For local testing (uncomment to use):
  // static const String baseUrl = 'http://192.168.29.25:8080';
  // static const String baseUrl = 'http://10.0.2.2:8080'; // Android Emulator
  // static const String baseUrl = 'http://localhost:8080'; // iOS Simulator

  static const String apiBaseUrl = '$baseUrl/api';

  // Auth endpoints
  static const String loginEndpoint = '$apiBaseUrl/auth/login';
  static const String logoutEndpoint = '$apiBaseUrl/auth/logout';
  static String getUserEndpoint(String userId) => '$apiBaseUrl/auth/user/$userId';

  // Chapter endpoints
  static const String chaptersEndpoint = '$apiBaseUrl/chapters';
  static String getChapterEndpoint(int id) => '$apiBaseUrl/chapters/$id';
  static String getChapterVideoEndpoint(int id) => '$apiBaseUrl/chapters/$id/video';
  static String getChapterQuizEndpoint(int id) => '$apiBaseUrl/chapters/$id/quiz';
  static String getChapterContentEndpoint(int id) => '$apiBaseUrl/chapters/$id/content';

  // Progress endpoints
  static const String progressEndpoint = '$apiBaseUrl/progress';
  static String getUserProgressEndpoint(String userId) => '$apiBaseUrl/progress/user/$userId';
  static String getAllUserProgressEndpoint(String userId) => '$apiBaseUrl/progress/user/$userId/all';
  static String getChapterProgressEndpoint(String userId, int chapterId) =>
      '$apiBaseUrl/progress/user/$userId/chapter/$chapterId';
  static String resetProgressEndpoint(String userId) => '$apiBaseUrl/progress/user/$userId/reset';

  // Quiz answer endpoints
  static const String submitQuizAnswerEndpoint = '$apiBaseUrl/quiz/submit';
  static String getQuizHistoryEndpoint(String userId, int chapterId) =>
      '$apiBaseUrl/quiz/history/user/$userId/chapter/$chapterId';
  static String getAllQuizHistoryEndpoint(String userId) =>
      '$apiBaseUrl/quiz/history/user/$userId';
  static String getQuizScoreEndpoint(String userId) =>
      '$apiBaseUrl/quiz/score/user/$userId';
  static String getQuestionAnswerHistoryEndpoint(String userId, int questionId) =>
      '$apiBaseUrl/quiz/history/user/$userId/question/$questionId';
  static String clearQuizHistoryEndpoint(String userId) =>
      '$apiBaseUrl/quiz/history/user/$userId/clear';

  // Quiz with history endpoints
  static String getQuizWithHistoryEndpoint(int chapterId, String userId) =>
      '$apiBaseUrl/quiz/chapter/$chapterId/with-history?user_id=$userId';
  static String getQuizResumePointEndpoint(String userId, int chapterId) =>
      '$apiBaseUrl/quiz/resume/user/$userId/chapter/$chapterId';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
}
