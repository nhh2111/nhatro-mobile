import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../controllers/auth_controller.dart';

class ApiClient {
  static bool _isRefreshing = false;

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token =
        prefs.getString('token') ?? prefs.getString('access_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<bool> _refreshToken() async {
    if (_isRefreshing) return false;
    _isRefreshing = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refresh_token') ?? '';

      if (refreshToken.isEmpty) {
        _isRefreshing = false;
        return false;
      }

      final response = await http.post(
        Uri.parse('${AppConfig.authUrl}/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh_token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newAccessToken = data['access_token'];
        final newRefreshToken = data['refresh_token'];

        await prefs.setString('token', newAccessToken);
        await prefs.setString('access_token', newAccessToken);
        await prefs.setString('refresh_token', newRefreshToken);

        print("[API CLIENT] Auto-Refresh Token THÀNH CÔNG!");
        _isRefreshing = false;
        return true;
      } else {
        print("Refresh Token đã chết. Ép đăng xuất!");
        await AuthController.logout();
        _isRefreshing = false;
        return false;
      }
    } catch (e) {
      _isRefreshing = false;
      return false;
    }
  }

  static Future<http.Response> _requestWithRetry(
    Future<http.Response> Function() requestFunc,
  ) async {
    var response = await requestFunc();

    if (response.statusCode == 401) {
      print("Token hết hạn. Đang xin cấp lại...");

      final isSuccess = await _refreshToken();

      if (isSuccess) {
        print(
          "[API CLIENT] Có Token mới. Thực hiện gọi lại API bị lỗi ban nãy...",
        );
        response = await requestFunc();
      }
    }

    return response;
  }

  static Future<http.Response> get(String url) async {
    return await _requestWithRetry(() async {
      final headers = await _getHeaders();
      return await http.get(Uri.parse(url), headers: headers);
    });
  }

  static Future<http.Response> post(
    String url,
    Map<String, dynamic> body,
  ) async {
    return await _requestWithRetry(() async {
      final headers = await _getHeaders();
      return await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
    });
  }

  static Future<http.Response> put(
    String url,
    Map<String, dynamic> body,
  ) async {
    return await _requestWithRetry(() async {
      final headers = await _getHeaders();
      return await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );
    });
  }

  static Future<http.Response> delete(String url) async {
    return await _requestWithRetry(() async {
      final headers = await _getHeaders();
      return await http.delete(Uri.parse(url), headers: headers);
    });
  }
}
