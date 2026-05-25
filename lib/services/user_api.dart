import 'dart:convert';
import 'package:nhatro_app/middlewares/api_client.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../dto/user_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';

class UserPagedResult {
  final List<User> items;
  final int pageCount;
  final int totalRecords;
  UserPagedResult({
    required this.items,
    required this.pageCount,
    required this.totalRecords,
  });
}

class UserApi extends BaseApiService {
  static Future<UserPagedResult> getUsers({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    try {
      String query = '?page=$page&pageSize=$pageSize';
      if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';

      final url = '${AppConfig.adminUrl}${ApiEndpoints.users}$query';
      final response = await ApiClient.get(url);

      if (response.statusCode != 200)
        return UserPagedResult(items: [], pageCount: 1, totalRecords: 0);

      final data = jsonDecode(response.body);
      if (data['errorCode'] != 200 || data['result'] == null)
        return UserPagedResult(items: [], pageCount: 1, totalRecords: 0);

      final resultData = data['result'];
      final List<dynamic> records = resultData['records'] ?? [];
      final int pageCount = resultData['pageCount'] ?? 1;

      return UserPagedResult(
        items: records.map((e) => User.fromJson(e)).toList(),
        pageCount: pageCount == 0 ? 1 : pageCount,
        totalRecords: resultData['recordCount'] ?? 0,
      );
    } catch (e) {
      return UserPagedResult(items: [], pageCount: 1, totalRecords: 0);
    }
  }

  static Future<bool> createUser(UserRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.users}',
      body: request.toJson(),
    );
  }

  static Future<bool> updateUser(int id, UserRequest request) async {
    return await BaseApiService().updateItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.users}/$id',
      body: request.toJson(),
    );
  }

  static Future<bool> deleteUser(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.users}/$id',
    );
  }
}
