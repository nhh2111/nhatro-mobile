import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:nhatro_app/middlewares/api_client.dart';
import '../config/app_config.dart';
import '../controllers/auth_controller.dart';
import '../models/models.dart';
import '../dto/task_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';

class TaskPagedResult {
  final List<Task> items;
  final int pageCount;
  final int totalRecords;
  TaskPagedResult({
    required this.items,
    required this.pageCount,
    required this.totalRecords,
  });
}

class TaskApi extends BaseApiService {
  static Future<TaskPagedResult> getTasks({
    int page = 1,
    int pageSize = 10,
    String search = '',
    String monthYear = '',
  }) async {
    try {
      String query = '?page=$page&pageSize=$pageSize';
      if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';

      if (monthYear.isNotEmpty) query += '&month_year=$monthYear';

      final url = '${AppConfig.generalUrl}${ApiEndpoints.tasks}$query';
      final response = await ApiClient.get(url);

      if (response.statusCode != 200)
        return TaskPagedResult(items: [], pageCount: 1, totalRecords: 0);

      final data = jsonDecode(response.body);
      if (data['errorCode'] != 200 || data['result'] == null)
        return TaskPagedResult(items: [], pageCount: 1, totalRecords: 0);

      final resultData = data['result'];
      final List<dynamic> records = resultData['records'] ?? [];
      final int pageCount = resultData['pageCount'] ?? 1;

      return TaskPagedResult(
        items: records.map((e) => Task.fromJson(e)).toList(),
        pageCount: pageCount == 0 ? 1 : pageCount,
        totalRecords: resultData['recordCount'] ?? 0,
      );
    } catch (e) {
      return TaskPagedResult(items: [], pageCount: 1, totalRecords: 0);
    }
  }

  static Future<bool> createTask(TaskRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.tasks}',
      body: request.toJson(),
    );
  }

  static Future<bool> updateTask(int id, TaskRequest request) async {
    return await BaseApiService().updateItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.tasks}/$id',
      body: request.toJson(),
    );
  }

  static Future<bool> deleteTask(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.tasks}/$id',
    );
  }

  static Future<String?> uploadTaskImage(File imageFile) async {
    try {
      var uri = Uri.parse(
        '${AppConfig.generalUrl}${ApiEndpoints.tasks}/upload-image',
      );
      var request = http.MultipartRequest('POST', uri);

      final token = await AuthController.getToken();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      var multipartFile = await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
      );
      request.files.add(multipartFile);
      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        var jsonResponse = jsonDecode(responseData);
        return jsonResponse['image_url'] ??
            jsonResponse['data']?['image_url'] ??
            jsonResponse['result']?['image_url'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
