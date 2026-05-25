import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';
import '../screens/login_screen.dart';
import '../config/app_config.dart';
import '../middlewares/api_client.dart';
import '../dto/auth_dto.dart';
import '../services/auth_api.dart';

class AuthController {
  static String currentRole = 'STAFF';

  static Future<void> loadInitialRole() async {
    final prefs = await SharedPreferences.getInstance();
    currentRole = prefs.getString('role') ?? 'STAFF';
  }

  static Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token =
        prefs.getString('token') ?? prefs.getString('access_token') ?? '';

    if (token.isNotEmpty) {
      currentRole = prefs.getString('role') ?? 'STAFF';
      return true;
    }
    return false;
  }

  static Future<void> saveAuthInfo(
    String accessToken,
    String refreshToken,
    String role,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('token', accessToken);
    await prefs.setString('access_token', accessToken);
    await prefs.setString('refresh_token', refreshToken);
    await prefs.setString('role', role);

    currentRole = role;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return token.isEmpty ? null : token;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('role');

    currentRole = 'STAFF';

    if (navigatorKey.currentContext != null) {
      Navigator.pushAndRemoveUntil(
        navigatorKey.currentContext!,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  static Future<bool> updateFcmToken(String fcmToken) async {
    try {
      final response = await ApiClient.put(
        '${AppConfig.generalUrl}/profile/me',
        {'fcm_token': fcmToken},
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  static Future<void> requestOtp(
    String email, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (email.trim().isEmpty || !email.contains('@')) {
      onError("Email không hợp lệ!");
      return;
    }

    final success = await AuthApi.sendOtp(SendOtpRequest(email: email));
    success
        ? onSuccess()
        : onError("Không tìm thấy tài khoản hoặc lỗi gửi mail.");
  }

  static Future<void> verifyAndReset(
    String email,
    String otp,
    String newPassword, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (otp.length != 6) {
      onError("Mã OTP phải gồm 6 chữ số!");
      return;
    }
    if (newPassword.length < 6) {
      onError("Mật khẩu mới phải từ 6 ký tự trở lên!");
      return;
    }

    final resetSuccess = await AuthApi.resetPassword(
      ResetPasswordRequest(email: email, code: otp, newPassword: newPassword),
    );

    resetSuccess
        ? onSuccess()
        : onError("Mã OTP không chính xác hoặc đã hết hạn!");
  }
}
