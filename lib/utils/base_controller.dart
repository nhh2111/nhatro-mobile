abstract class BaseController<T> {
  Future<void> saveItem({
    int? id,
    required dynamic request,
    required Function() onSuccess,
    required Function(String) onError,
    required Future<bool> Function(dynamic) createFn,
    required Future<bool> Function(int, dynamic) updateFn,
  }) async {
    bool success;
    if (id == null) {
      success = await createFn(request);
    } else {
      success = await updateFn(id, request);
    }

    if (success) {
      onSuccess();
    } else {
      onError("Thao tác thất bại, vui lòng kiểm tra lại quyền hoặc kết nối.");
    }
  }

  Future<void> deleteItem({
    required int id,
    required Function() onSuccess,
    required Function(String) onError,
    required Future<bool> Function(int) deleteFn,
    String? errorMessage,
  }) async {
    final success = await deleteFn(id);
    if (success) {
      onSuccess();
    } else {
      onError(errorMessage ?? "Không thể xóa mục này. Vui lòng kiểm tra lại!");
    }
  }

  Future<List<T>> fetchItems({
    required Future<List<T>> Function() fetchFn,
  }) async {
    return await fetchFn();
  }
}
