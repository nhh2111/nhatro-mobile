import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../middlewares/api_client.dart';
import '../models/models.dart';
import '../controllers/auth_controller.dart';

class ApiService {
  static Future<User?> getProfile() async {
    try {
      final response = await ApiClient.get(
        '${AppConfig.generalUrl}/profile/me',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return User.fromJson(data['result'] ?? data);
      }
      return null;
    } catch (e) {
      print("Lỗi getProfile: $e");
      return null;
    }
  }

  static Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await ApiClient.put(
        '${AppConfig.generalUrl}/profile/me',
        data,
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Lỗi updateProfile: $e");
      return false;
    }
  }

  static Future<bool> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final response = await ApiClient.put(
        '${AppConfig.generalUrl}/profile/password',
        {'old_password': oldPassword, 'new_password': newPassword},
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Lỗi changePassword: $e");
      return false;
    }
  }

  static Future<String?> uploadImage(File imageFile) async {
    try {
      final token = await AuthController.getToken();
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${AppConfig.generalUrl}/upload'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print("Upload Response: $data");

        if (data['url'] is String) return data['url'];
        if (data['file_path'] is String) return data['file_path'];
        if (data['result'] is String) return data['result'];
        if (data['data'] is String) return data['data'];

        if (data['data'] is Map) {
          if (data['data']['url'] is String) return data['data']['url'];
          if (data['data']['file_path'] is String) {
            return data['data']['file_path'];
          }
        }

        if (data['result'] is Map) {
          if (data['result']['url'] is String) return data['result']['url'];
          if (data['result']['file_path'] is String) {
            return data['result']['file_path'];
          }
        }

        print("Không tìm thấy đường dẫn ảnh trong response!");
        return null;
      }

      print("Upload thất bại. Status code: ${response.statusCode}");
      return null;
    } catch (e) {
      print("Lỗi Upload: $e");
      return null;
    }
  }
}
