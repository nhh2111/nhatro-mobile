import '../dto/house_dto.dart';
import '../services/house_service.dart';
import '../utils/constants.dart';
import '../utils/validation_helper.dart';

class HouseController {
  static Future<HousePaginationResult> fetchHouses({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async => await HouseService.getHouses(
    page: page,
    pageSize: pageSize,
    search: search,
  );

  static Future<void> saveHouse({
    int? id,
    required HouseRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final validation = ValidationHelper.validateMultiple({
      'Tên': request.name,
      'Địa chỉ': request.address,
    });

    if (validation != null) {
      onError(validation);
      return;
    }

    final success = id == null
        ? await HouseService.createHouse(request)
        : await HouseService.updateHouse(id, request);

    success ? onSuccess() : onError(ErrorMessages.operationFailed);
  }

  static Future<void> deleteHouse(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await HouseService.deleteHouse(id);
    success ? onSuccess() : onError(ErrorMessages.cannotDeleteHouse);
  }
}
