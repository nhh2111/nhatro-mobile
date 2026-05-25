import '../models/models.dart';
import '../dto/meter_reading_dto.dart';
import '../services/meter_reading_api.dart';
import '../utils/search_pagination_utils.dart';

class MeterReadingController {
  static Future<MeterReadingPaginationResult> fetchReadings({
    int? houseId,
    String? billingMonth,
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async => await MeterReadingApi.getReadings(
    houseId: houseId,
    billingMonth: billingMonth,
    page: page,
    pageSize: pageSize,
    search: search,
  );

  static Future<List<MeterReading>> fetchAllReadings({int? houseId}) async =>
      await MeterReadingApi.getAllReadings(houseId: houseId);

  static Future<double> fetchLatestIndex(
    int roomId,
    int serviceId,
    String date,
  ) async {
    return await MeterReadingApi.getLatestIndex(roomId, serviceId, date);
  }

  static Future<void> saveReading({
    int? id,
    required MeterReadingRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (request.roomId <= 0 || request.serviceId <= 0) {
      onError("Vui lòng chọn phòng và dịch vụ!");
      return;
    }
    if (request.newIndex < request.oldIndex) {
      onError("Chỉ số mới không được nhỏ hơn chỉ số cũ!");
      return;
    }
    if (request.billingMonth.isEmpty) {
      onError("Vui lòng nhập tháng chốt!");
      return;
    }

    bool success;
    if (id == null) {
      success = await MeterReadingApi.addReading(request);
    } else {
      success = await MeterReadingApi.updateReading(id, request);
    }

    success
        ? onSuccess()
        : onError("Thao tác thất bại, vui lòng kiểm tra lại kết nối.");
  }

  static Future<void> deleteReading(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await MeterReadingApi.deleteReading(id);
    success
        ? onSuccess()
        : onError(
            "Không thể xóa chỉ số này. Có thể nó đã được tính vào hóa đơn!",
          );
  }
}
