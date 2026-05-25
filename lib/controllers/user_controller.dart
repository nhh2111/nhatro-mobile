import '../dto/user_dto.dart';
import '../services/user_api.dart';

class UserController {
  static Future<UserPagedResult> fetchUsers({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async {
    return await UserApi.getUsers(
      page: page,
      pageSize: pageSize,
      search: search,
    );
  }

  static Future<void> saveUser({
    int? id,
    required UserRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (request.fullName.trim().isEmpty) {
      onError("Họ tên không được để trống!");
      return;
    }
    if (request.email.trim().isEmpty || !request.email.contains('@')) {
      onError("Email không hợp lệ!");
      return;
    }

    bool success;
    if (id == null) {
      success = await UserApi.createUser(request);
    } else {
      success = await UserApi.updateUser(id, request);
    }

    success
        ? onSuccess()
        : onError("Thao tác thất bại. Email có thể đã tồn tại!");
  }

  static Future<void> deleteUser(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await UserApi.deleteUser(id);
    success ? onSuccess() : onError("Không thể xóa người dùng này.");
  }
}
