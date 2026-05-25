import 'dart:convert';
import '../config/app_config.dart';
import '../middlewares/api_client.dart';
import '../models/models.dart';
import '../dto/meter_reading_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';
import '../utils/search_pagination_utils.dart';

class MeterReadingApi extends BaseApiService {
  static Future<MeterReadingPaginationResult> getReadings({
    int? houseId,
    String? billingMonth,
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    try {
      String query = '?';
      if (houseId != null) {
        query += 'house_id=$houseId&';
      }

      if (billingMonth != null && billingMonth.isNotEmpty) {
        query += 'month=$billingMonth';
      }

      final url = '${AppConfig.generalUrl}${ApiEndpoints.meterReadings}$query';
      print("GỌI API ĐIỆN NƯỚC: $url");
      final response = await ApiClient.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['errorCode'] == 200 && data['result'] != null) {
          final resultData = data['result'];
          final List rawData = resultData['data'] ?? [];

          List<MeterReading> items = rawData
              .map((e) => MeterReading.fromJson(e))
              .toList();

          return MeterReadingPaginationResult(
            items: items,
            totalRecords: items.length,
            pageCount: 1,
          );
        }
      }
      return MeterReadingPaginationResult(
        items: [],
        totalRecords: 0,
        pageCount: 1,
      );
    } catch (e) {
      print("LỖI API getReadings: $e");
      return MeterReadingPaginationResult(
        items: [],
        totalRecords: 0,
        pageCount: 1,
      );
    }
  }

  static Future<List<MeterReading>> getAllReadings({int? houseId}) async {
    String query = PaginationDefaults.getPageQuery(pageSize: 1000);
    if (houseId != null) {
      query += '&house_id=$houseId';
    }
    String url = '${AppConfig.generalUrl}${ApiEndpoints.meterReadings}$query';

    return await BaseApiService().fetchList<MeterReading>(
      url: url,
      fromJson: (json) => MeterReading.fromJson(json),
    );
  }

  static Future<double> getLatestIndex(
    int roomId,
    int serviceId,
    String date,
  ) async {
    try {
      final response = await ApiClient.get(
        '${AppConfig.generalUrl}${ApiEndpoints.meterReadings}/latest-index?room_id=$roomId&service_id=$serviceId&date=$date',
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final resultData = data['result'];
        return (resultData?['old_index'] ?? data['old_index'] ?? 0).toDouble();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  static Future<bool> addReading(MeterReadingRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.meterReadings}',
      body: request.toJson(),
    );
  }

  static Future<bool> updateReading(int id, MeterReadingRequest request) async {
    return await BaseApiService().updateItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.meterReadings}/$id',
      body: request.toJson(),
    );
  }

  static Future<bool> deleteReading(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.meterReadings}/$id',
    );
  }
}
