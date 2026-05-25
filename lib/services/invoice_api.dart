import 'dart:convert';
import 'package:nhatro_app/middlewares/api_client.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../dto/invoice_dto.dart';
import '../utils/base_api_service.dart';
import '../utils/constants.dart';
import '../utils/search_pagination_utils.dart';

class InvoiceApi extends BaseApiService {
  static Future<InvoicePaginationResult> getInvoices({
    String? monthYear,
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    try {
      String query = '?page=$page&pageSize=$pageSize';

      if (search.isNotEmpty) {
        query += '&search=${Uri.encodeComponent(search)}';
      }

      if (monthYear != null && monthYear.isNotEmpty) {
        query += '&month_year=$monthYear';
      }

      final url = '${AppConfig.generalUrl}${ApiEndpoints.invoices}$query';
      final response = await ApiClient.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['errorCode'] == 200 && data['result'] != null) {
          final resultData = data['result'];
          final List records = resultData['records'] ?? [];
          final invoices = records.map((e) => Invoice.fromJson(e)).toList();

          return InvoicePaginationResult(
            items: invoices,
            totalRecords: resultData['recordCount'] ?? 0,
            pageCount: resultData['pageCount'] ?? 1,
          );
        }
      }

      return InvoicePaginationResult(items: [], totalRecords: 0, pageCount: 1);
    } catch (e) {
      print("Lỗi getInvoices: $e");
      return InvoicePaginationResult(items: [], totalRecords: 0, pageCount: 1);
    }
  }

  static Future<List<Invoice>> getAllInvoices() async {
    return await BaseApiService().fetchList<Invoice>(
      url:
          '${AppConfig.generalUrl}${ApiEndpoints.invoices}${PaginationDefaults.getPageQuery(pageSize: 1000)}',
      fromJson: (json) => Invoice.fromJson(json),
    );
  }

  static Future<bool> generateInvoices(GenerateInvoiceRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.invoices}/generate',
      body: request.toJson(),
    );
  }

  static Future<bool> payInvoice(PayInvoiceRequest request) async {
    return await BaseApiService().createItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.invoices}/pay',
      body: request.toJson(),
    );
  }

  static Future<bool> deleteInvoice(int id) async {
    return await BaseApiService().deleteItem(
      url: '${AppConfig.generalUrl}${ApiEndpoints.invoices}/$id',
    );
  }
}
