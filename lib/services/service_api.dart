import 'dart:convert';
import 'package:nhatro_app/middlewares/api_client.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../dto/service_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';
import '../utils/search_pagination_utils.dart';

class ServiceApi extends BaseApiService {
  static Future<ServicePaginationResult> getServices({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    try {
      String query = '?page=$page&pageSize=$pageSize';
      if (search.isNotEmpty) {
        query += '&search=${Uri.encodeComponent(search)}';
      }

      final url = '${AppConfig.generalUrl}${ApiEndpoints.services}$query';
      final response = await ApiClient.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['errorCode'] == 200 && data['result'] != null) {
          final resultData = data['result'];
          final List<dynamic> records = resultData['records'] ?? [];

          return ServicePaginationResult(
            items: records.map((e) => Service.fromJson(e)).toList(),
            totalRecords: resultData['recordCount'] ?? 0,
            pageCount: resultData['pageCount'] ?? 1,
          );
        }
      }
      return ServicePaginationResult(items: [], totalRecords: 0, pageCount: 1);
    } catch (e) {
      return ServicePaginationResult(items: [], totalRecords: 0, pageCount: 1);
    }
  }

  static Future<List<Service>> getAllServices() async {
    return await BaseApiService().fetchList<Service>(
      url:
          '${AppConfig.generalUrl}${ApiEndpoints.services}${PaginationDefaults.getPageQuery(pageSize: 1000)}',
      fromJson: (json) => Service.fromJson(json),
    );
  }

  static Future<bool> createService(ServiceRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.services}',
      body: request.toJson(),
    );
  }

  static Future<bool> updateService(int id, ServiceRequest request) async {
    return await BaseApiService().updateItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.services}/$id',
      body: request.toJson(),
    );
  }

  static Future<bool> deleteService(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.services}/$id',
    );
  }
}
