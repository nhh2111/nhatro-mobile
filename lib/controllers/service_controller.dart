import '../models/models.dart';
import '../dto/service_dto.dart';
import '../services/service_api.dart';
import '../utils/search_pagination_utils.dart';

class ServiceController {
  static Future<ServicePaginationResult> fetchServices({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async => await ServiceApi.getServices(
    page: page,
    pageSize: pageSize,
    search: search,
  );

  static Future<List<Service>> fetchAllServices() async =>
      await ServiceApi.getAllServices();

  static Future<void> saveService({
    int? id,
    required ServiceRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (request.name.trim().isEmpty || request.unit.trim().isEmpty) {
      onError("Tên dịch vụ và Đơn vị tính không được để trống!");
      return;
    }
    if (request.unitPrice < 0) {
      onError("Đơn giá không hợp lệ!");
      return;
    }

    bool success;
    if (id == null) {
      success = await ServiceApi.createService(request);
    } else {
      success = await ServiceApi.updateService(id, request);
    }

    success ? onSuccess() : onError("Có lỗi xảy ra, vui lòng thử lại sau.");
  }

  static Future<void> deleteService(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await ServiceApi.deleteService(id);
    success
        ? onSuccess()
        : onError(
            "Không thể xóa dịch vụ này. Có thể nó đang được gán cho các phòng!",
          );
  }
}
