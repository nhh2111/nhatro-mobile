import 'dart:convert';

import '../config/app_config.dart';
import '../models/models.dart';
import '../dto/house_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';
import '../middlewares/api_client.dart';

class HousePaginationResult {
  final List<House> houses;
  final int totalRecords;
  final int pageCount;

  HousePaginationResult({
    required this.houses,
    required this.totalRecords,
    required this.pageCount,
  });
}

class HouseService extends BaseApiService {
  static Future<HousePaginationResult> getHouses({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    try {
      final query =
          '?page=$page&pageSize=$pageSize&search=${Uri.encodeComponent(search)}';
      final response = await ApiClient.get(
        '${AppConfig.generalUrl}${ApiEndpoints.houses}$query',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['errorCode'] == 200 && data['result'] != null) {
          final resultData = data['result'];
          final List records = resultData['records'] ?? [];
          return HousePaginationResult(
            houses: records.map((json) => House.fromJson(json)).toList(),
            totalRecords: resultData['recordCount'] ?? 0,
            pageCount: resultData['pageCount'] ?? 1,
          );
        }
      }
      return HousePaginationResult(houses: [], totalRecords: 0, pageCount: 1);
    } catch (e) {
      return HousePaginationResult(houses: [], totalRecords: 0, pageCount: 1);
    }
  }

  static Future<bool> createHouse(HouseRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.houses}',
      body: request.toJson(),
    );
  }

  static Future<bool> updateHouse(int id, HouseRequest request) async {
    return await BaseApiService().updateItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.houses}/$id',
      body: request.toJson(),
    );
  }

  static Future<bool> deleteHouse(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.houses}/$id',
    );
  }
}
