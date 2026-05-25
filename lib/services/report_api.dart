import 'dart:convert';
import '../config/app_config.dart';
import '../middlewares/api_client.dart';

class ReportApi {
  static Future<Map<String, dynamic>?> getProfitLoss(
    String month,
    String year, {
    int? houseId,
  }) async {
    try {
      String url =
          '${AppConfig.adminUrl}/reports/profit-loss?month=$month&year=$year';
      if (houseId != null) {
        url += '&house_id=$houseId';
      }

      final response = await ApiClient.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] ?? data['result'] ?? data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getDashboardData(
    String month,
    String year, {
    int? houseId,
  }) async {
    try {
      String url =
          '${AppConfig.adminUrl}/reports/dashboard?month=$month&year=$year';
      if (houseId != null) {
        url += '&house_id=$houseId';
      }

      final response = await ApiClient.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'] ?? data['result']?['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
