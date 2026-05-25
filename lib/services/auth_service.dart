import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(
    String account,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.authUrl}/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': account, 'password': password}),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': {
            'token': responseData['access_token'],
            'refresh_token': responseData['refresh_token'] ?? '',
            'role': responseData['role'] ?? 'STAFF',
          },
        };
      } else {
        return {
          'success': false,
          'message': responseData['error'] ?? 'Lỗi đăng nhập!',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối đến Server: $e'};
    }
  }
}
