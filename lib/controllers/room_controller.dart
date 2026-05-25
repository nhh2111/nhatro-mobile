import '../dto/room_dto.dart';
import '../services/room_service.dart';
import '../utils/constants.dart';
import '../utils/validation_helper.dart';

class RoomController {
  static Future<RoomPaginationResult> fetchRooms({
    int? houseId,
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async => await RoomApiService.getRooms(
    houseId: houseId,
    page: page,
    pageSize: pageSize,
    search: search,
  );

  static Future<void> saveRoom({
    int? id,
    required RoomRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final roomValidation = ValidationHelper.validateName(
      request.roomNumber.isEmpty ? null : request.roomNumber,
      fieldName: 'Mã phòng',
    );

    if (roomValidation != null) {
      onError(roomValidation);
      return;
    }

    final houseValidation = ValidationHelper.validateIdRequired(
      request.houseId > 0 ? request.houseId : null,
      fieldName: 'khu trọ',
    );
    if (houseValidation != null) {
      onError(houseValidation);
      return;
    }

    final priceValidation = ValidationHelper.validatePositiveNumber(
      request.basePrice,
      fieldName: 'Giá thuê',
    );
    if (priceValidation != null) {
      onError(priceValidation);
      return;
    }

    final success = id == null
        ? await RoomApiService.createRoom(request)
        : await RoomApiService.updateRoom(id, request);

    success ? onSuccess() : onError(ErrorMessages.operationFailed);
  }

  static Future<void> deleteRoom(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await RoomApiService.deleteRoom(id);
    success ? onSuccess() : onError(ErrorMessages.cannotDeleteRoom);
  }
}
