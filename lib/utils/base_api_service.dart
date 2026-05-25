import '../middlewares/api_client.dart';
import 'api_response.dart';

class BaseApiService {
  Future<List<T>> fetchList<T>({
    required String url,
    required T Function(Map<String, dynamic>) fromJson,
    void Function(String)? onError,
  }) async {
    try {
      final response = await ApiClient.get(url);
      if (ApiResponse.isSuccess(response.statusCode)) {
        final listData = ApiResponse.extractListData(response.body);
        return listData
            .map((json) => fromJson(json as Map<String, dynamic>))
            .toList();
      }
      onError?.call('Lỗi: ${response.statusCode}');
      return [];
    } catch (e) {
      onError?.call('Lỗi kết nối: $e');
      return [];
    }
  }

  Future<bool> createItem({
    required String url,
    required Map<String, dynamic> body,
    void Function(String)? onError,
  }) async {
    try {
      final response = await ApiClient.post(url, body);
      return ApiResponse.isSuccess(response.statusCode);
    } catch (e) {
      onError?.call('Lỗi tạo: $e');
      return false;
    }
  }

  Future<bool> updateItem({
    required String url,
    required Map<String, dynamic> body,
    void Function(String)? onError,
  }) async {
    try {
      final response = await ApiClient.put(url, body);
      return ApiResponse.isSuccess(response.statusCode);
    } catch (e) {
      onError?.call('Lỗi cập nhật: $e');
      return false;
    }
  }

  Future<bool> deleteItem({
    required String url,
    void Function(String)? onError,
  }) async {
    try {
      final response = await ApiClient.delete(url);
      return response.statusCode == 200;
    } catch (e) {
      onError?.call('Lỗi xóa: $e');
      return false;
    }
  }

  Future<bool> updateItemEmpty({
    required String url,
    void Function(String)? onError,
  }) async {
    try {
      final response = await ApiClient.put(url, {});
      return response.statusCode == 200;
    } catch (e) {
      onError?.call('Lỗi cập nhật: $e');
      return false;
    }
  }
}
