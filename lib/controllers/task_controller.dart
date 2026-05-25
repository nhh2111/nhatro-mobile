import '../dto/task_dto.dart';
import '../services/task_api.dart';

class TaskController {
  static Future<TaskPagedResult> fetchTasks({
    int page = 1,
    int pageSize = 10,
    String search = '',
    String monthYear = '',
  }) async {
    return await TaskApi.getTasks(
      page: page,
      pageSize: pageSize,
      search: search,
      monthYear: monthYear,
    );
  }

  static Future<void> saveTask({
    int? id,
    required TaskRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (request.houseId <= 0) {
      onError("Vui lòng chọn Khu trọ xảy ra sự cố!");
      return;
    }
    if (request.title.trim().isEmpty) {
      onError("Tiêu đề công việc không được để trống!");
      return;
    }

    bool success;
    if (id == null) {
      success = await TaskApi.createTask(request);
    } else {
      success = await TaskApi.updateTask(id, request);
    }

    success ? onSuccess() : onError("Có lỗi xảy ra, không thể lưu công việc.");
  }

  static Future<void> deleteTask(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await TaskApi.deleteTask(id);
    success ? onSuccess() : onError("Không thể xóa công việc này.");
  }
}
