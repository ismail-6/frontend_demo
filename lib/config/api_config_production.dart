class ApiConfig {
  // ========================================
  // PRODUCTION CONFIGURATION
  // ========================================
  // TODO: Replace with your actual production server URL
  static const String baseUrl = 'http://YOUR_SERVER_IP:8080';
  
  // For local testing during development:
  // - Android emulator: http://10.0.2.2:8080
  // - iOS simulator: http://localhost:8080
  // - Physical device: http://YOUR_COMPUTER_IP:8080
  //
  // For production deployment:
  // - Replace with actual server URL: https://api.learnhub.com
  // - Or use IP: http://YOUR_SERVER_IP:8080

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

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
}
