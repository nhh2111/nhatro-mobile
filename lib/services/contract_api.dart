import 'dart:convert';
import 'package:nhatro_app/middlewares/api_client.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../dto/contract_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';
import '../utils/search_pagination_utils.dart';

class ContractApi extends BaseApiService {
  static Future<ContractPaginationResult> getContracts({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    try {
      String query = '?page=$page&pageSize=$pageSize';
      if (search.isNotEmpty) {
        query += '&search=${Uri.encodeComponent(search)}';
      }

      final url = '${AppConfig.generalUrl}${ApiEndpoints.contracts}$query';
      final response = await ApiClient.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['errorCode'] == 200 && data['result'] != null) {
          final resultData = data['result'];
          final List<dynamic> records = resultData['records'] ?? [];

          return ContractPaginationResult(
            items: records.map((e) => Contract.fromJson(e)).toList(),
            totalRecords: resultData['recordCount'] ?? 0,
            pageCount: resultData['pageCount'] ?? 1,
          );
        }
      }
      return ContractPaginationResult(items: [], totalRecords: 0, pageCount: 1);
    } catch (e) {
      return ContractPaginationResult(items: [], totalRecords: 0, pageCount: 1);
    }
  }

  static Future<List<Contract>> getAllContracts() async {
    return await BaseApiService().fetchList<Contract>(
      url:
          '${AppConfig.generalUrl}${ApiEndpoints.contracts}${PaginationDefaults.getPageQuery(pageSize: 1000)}',
      fromJson: (json) => Contract.fromJson(json),
    );
  }

  static Future<bool> createContract(ContractRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.contracts}',
      body: request.toJson(),
    );
  }

  static Future<bool> terminateContract(int id) async {
    return await BaseApiService().updateItemEmpty(
      url: '${AppConfig.generalUrl}${ApiEndpoints.contracts}/$id/terminate',
    );
  }
}
