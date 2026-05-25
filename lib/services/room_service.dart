import 'dart:convert';
import 'package:nhatro_app/middlewares/api_client.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../dto/room_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';

class RoomPaginationResult {
  final List<Room> rooms;
  final int totalRecords;
  final int pageCount;

  RoomPaginationResult({
    required this.rooms,
    required this.totalRecords,
    required this.pageCount,
  });
}

class RoomApiService extends BaseApiService {
  static Future<RoomPaginationResult> getRooms({
    int? houseId,
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    try {
      String query =
          '?page=$page&pageSize=$pageSize&search=${Uri.encodeComponent(search)}';
      if (houseId != null) query += '&house_id=$houseId';

      final url = '${AppConfig.generalUrl}/rooms$query';
      final response = await ApiClient.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['errorCode'] == 200 && data['result'] != null) {
          final resultData = data['result'];
          final List records = resultData['records'] ?? [];
          final rooms = records.map((e) => Room.fromJson(e)).toList();

          return RoomPaginationResult(
            rooms: rooms,
            totalRecords: resultData['recordCount'] ?? 0,
            pageCount: resultData['pageCount'] ?? 1,
          );
        }
      }
      return RoomPaginationResult(rooms: [], totalRecords: 0, pageCount: 1);
    } catch (e) {
      print("Lỗi API getRooms: $e");
      return RoomPaginationResult(rooms: [], totalRecords: 0, pageCount: 1);
    }
  }

  static Future<bool> createRoom(RoomRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.rooms}',
      body: request.toJson(),
    );
  }

  static Future<bool> updateRoom(int id, RoomRequest request) async {
    return await BaseApiService().updateItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.rooms}/$id',
      body: request.toJson(),
    );
  }

  static Future<bool> deleteRoom(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.rooms}/$id',
    );
  }

  static Future<List<Service>> getServicesForRoom(int roomId) async {
    try {
      final response = await ApiClient.get(
        '${AppConfig.generalUrl}/rooms/$roomId/services',
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final dynamic resultData = data['result'] ?? data['data'];

        if (resultData is List) {
          return resultData.map((json) => Service.fromJson(json)).toList();
        } else if (resultData is Map && resultData['records'] != null) {
          final List records = resultData['records'];
          return records.map((json) => Service.fromJson(json)).toList();
        }
      }
      return [];
    } catch (e) {
      print("Lỗi lấy dịch vụ phòng: $e");
      return [];
    }
  }

  static Future<bool> assignServicesToRoom(
    int roomId,
    List<int> serviceIds,
  ) async {
    try {
      final response = await ApiClient.post(
        '${AppConfig.generalUrl}/rooms/$roomId/services',
        {'service_ids': serviceIds},
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}
