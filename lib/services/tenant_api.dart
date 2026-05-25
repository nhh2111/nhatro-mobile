import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/models.dart';
import '../dto/tenant_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';
import '../controllers/auth_controller.dart';
import '../middlewares/api_client.dart';

class TenantPagedResult {
  final List<Tenant> tenants;
  final int pageCount;
  final int totalRecords;

  TenantPagedResult({
    required this.tenants,
    required this.pageCount,
    required this.totalRecords,
  });
}

class TenantApi extends BaseApiService {
  static Future<TenantPagedResult> getTenants({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    try {
      final query =
          '?page=$page&pageSize=$pageSize&search=${Uri.encodeComponent(search)}';

      final response = await ApiClient.get(
        '${AppConfig.generalUrl}${ApiEndpoints.tenants}$query',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['errorCode'] == 200 && data['result'] != null) {
          final resultData = data['result'];
          final List records = resultData['records'] ?? [];
          final int pageCount = resultData['pageCount'] ?? 1;
          return TenantPagedResult(
            tenants: records.map((json) => Tenant.fromJson(json)).toList(),
            pageCount: pageCount == 0 ? 1 : pageCount,
            totalRecords: resultData['recordCount'] ?? 0,
          );
        }
      }
      return TenantPagedResult(tenants: [], pageCount: 1, totalRecords: 0);
    } catch (e) {
      print("Lỗi getTenants: $e");
      return TenantPagedResult(tenants: [], pageCount: 1, totalRecords: 0);
    }
  }

  static Future<bool> createTenant(TenantRequest request) async {
    try {
      var uri = Uri.parse('${AppConfig.generalUrl}${ApiEndpoints.tenants}');
      var multipartRequest = http.MultipartRequest('POST', uri);

      final token = await AuthController.getToken() ?? '';
      multipartRequest.headers['Authorization'] = 'Bearer $token';

      multipartRequest.fields['full_name'] = request.fullName;
      multipartRequest.fields['cccd'] = request.cccd;
      multipartRequest.fields['phone'] = request.phone;
      multipartRequest.fields['dob'] = request.dob;
      multipartRequest.fields['gender'] = request.gender;
      multipartRequest.fields['address'] = request.address;
      multipartRequest.fields['motorbike_count'] = request.motorbikeCount
          .toString();
      multipartRequest.fields['car_count'] = request.carCount.toString();
      multipartRequest.fields['license_plates'] = request.licensePlates;
      multipartRequest.fields['image_url'] = request.imageUrl;

      var streamedResponse = await multipartRequest.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("--- CREATE TENANT RESPONSE ---");
      print("Status: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['errorCode'] != null && data['errorCode'] != 200) {
          print("BACKEND TỪ CHỐI LƯU: ${data['errorMessage']}");
          return false;
        }
        return true;
      }
      return false;
    } catch (e) {
      print("Lỗi API createTenant: $e");
      return false;
    }
  }

  static Future<bool> updateTenant(int id, TenantRequest request) async {
    try {
      var uri = Uri.parse('${AppConfig.generalUrl}${ApiEndpoints.tenants}/$id');
      var multipartRequest = http.MultipartRequest('PUT', uri);

      final token = await AuthController.getToken() ?? '';
      multipartRequest.headers['Authorization'] = 'Bearer $token';

      multipartRequest.fields['full_name'] = request.fullName;
      multipartRequest.fields['cccd'] = request.cccd;
      multipartRequest.fields['phone'] = request.phone;
      multipartRequest.fields['dob'] = request.dob;
      multipartRequest.fields['gender'] = request.gender;
      multipartRequest.fields['address'] = request.address;
      multipartRequest.fields['motorbike_count'] = request.motorbikeCount
          .toString();
      multipartRequest.fields['car_count'] = request.carCount.toString();
      multipartRequest.fields['license_plates'] = request.licensePlates;
      multipartRequest.fields['image_url'] = request.imageUrl;

      var streamedResponse = await multipartRequest.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("--- UPDATE TENANT RESPONSE ---");
      print("Status: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['errorCode'] != null && data['errorCode'] != 200) {
          print("BACKEND TỪ CHỐI LƯU: ${data['errorMessage']}");
          return false;
        }
        return true;
      }
      return false;
    } catch (e) {
      print("Lỗi API updateTenant: $e");
      return false;
    }
  }

  static Future<bool> deleteTenant(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.tenants}/$id',
    );
  }
}
