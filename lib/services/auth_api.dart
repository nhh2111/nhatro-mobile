import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../dto/auth_dto.dart';

class AuthApi {
  static Future<bool> sendOtp(SendOtpRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.authUrl}/request-password-reset'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> verifyOtp(
    VerifyOtpRequest request,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.authUrl}/verify-otp'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      );

      print("Verify OTP Response: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print("Verify OTP Error: $e");
      return null;
    }
  }

  static Future<bool> resetPassword(ResetPasswordRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.authUrl}/confirm-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> register(RegisterRequest request) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.authUrl}/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(request.toJson()),
      );
      print(response.body);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}
