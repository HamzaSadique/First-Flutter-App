class ApiConfig {
  // === YOUR CORRECT IP ADDRESS ===
  static const String baseUrl = 'http://192.168.10.2:8000/api/v1';
  
  // For Android Emulator:
  // static const String baseUrl = 'http://10.0.2.2:8000/api/v1';
  
  // For Chrome/Web:
  // static const String baseUrl = 'http://localhost:8000/api/v1';
  
  // API Endpoints (routes)
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String profile = '/auth/me';
  static const String logout = '/auth/logout';
  static const String todos = '/todos';
  
  // Timeout for API calls (30 seconds)
  static const Duration timeout = Duration(seconds: 30);
}