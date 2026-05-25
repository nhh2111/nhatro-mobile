import 'dart:convert';
import 'package:nhatro_app/middlewares/api_client.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../dto/transaction_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';

class TransactionPagedResult {
  final List<Transaction> items;
  final int pageCount;
  final int totalRecords;
  TransactionPagedResult({
    required this.items,
    required this.pageCount,
    required this.totalRecords,
  });
}

class TransactionApi extends BaseApiService {
  static Future<TransactionPagedResult> getTransactions({
    int page = 1,
    int pageSize = 10,
    String search = '',
    String monthYear = '',
  }) async {
    try {
      String query = '?page=$page&pageSize=$pageSize';
      if (search.isNotEmpty) query += '&search=${Uri.encodeComponent(search)}';
      if (monthYear.isNotEmpty) query += '&month_year=$monthYear';

      final url = '${AppConfig.generalUrl}${ApiEndpoints.transactions}$query';
      final response = await ApiClient.get(url);

      if (response.statusCode != 200)
        return TransactionPagedResult(items: [], pageCount: 1, totalRecords: 0);

      final data = jsonDecode(response.body);
      if (data['errorCode'] != 200 || data['result'] == null)
        return TransactionPagedResult(items: [], pageCount: 1, totalRecords: 0);

      final resultData = data['result'];
      final List<dynamic> records = resultData['records'] ?? [];
      final int pageCount = resultData['pageCount'] ?? 1;

      return TransactionPagedResult(
        items: records.map((e) => Transaction.fromJson(e)).toList(),
        pageCount: pageCount == 0 ? 1 : pageCount,
        totalRecords: resultData['recordCount'] ?? 0,
      );
    } catch (e) {
      return TransactionPagedResult(items: [], pageCount: 1, totalRecords: 0);
    }
  }

  static Future<bool> createTransaction(TransactionRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.transactions}',
      body: request.toJson(),
    );
  }

  static Future<bool> updateTransaction(
    int id,
    TransactionRequest request,
  ) async {
    return await BaseApiService().updateItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.transactions}/$id',
      body: request.toJson(),
    );
  }

  static Future<bool> deleteTransaction(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.adminUrl}${ApiEndpoints.transactions}/$id',
    );
  }
}
