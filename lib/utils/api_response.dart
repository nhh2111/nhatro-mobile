import 'dart:convert';

class ApiResponse {
  static bool isSuccess(int statusCode) {
    return statusCode == 200 || statusCode == 201;
  }

  static dynamic extractData(String body) {
    final data = jsonDecode(body);
    return data['result']['data'] ??
        data['result']['records'] ??
        data['result'] ??
        data;
  }

  static List<dynamic> extractListData(String body) {
    final result = extractData(body);
    if (result is List) return result;
    return [];
  }

  static dynamic extractSingleData(String body) {
    final result = extractData(body);
    if (result is Map) return result;
    if (result is List && result.isNotEmpty) return result.first;
    return null;
  }
}
