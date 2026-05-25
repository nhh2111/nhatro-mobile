class AppConfig {
  // static const String serverUrl = 'https://api-nhatro-backend.onrender.com';
  static const String serverUrl = 'http://10.0.2.2:8080';

  static const String baseUrl = '$serverUrl/api';

  static const String authUrl = '$baseUrl/auth';
  static const String adminUrl = '$baseUrl/admin';
  static const String generalUrl = '$baseUrl/general';
}
