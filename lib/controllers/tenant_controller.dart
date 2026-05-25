import '../dto/tenant_dto.dart';
import '../services/tenant_api.dart';
import '../utils/constants.dart';
import '../utils/validation_helper.dart';

class TenantController {
  static Future<TenantPagedResult> fetchTenants({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async => await TenantApi.getTenants(
    page: page,
    pageSize: pageSize,
    search: search,
  );

  static Future<void> saveTenant({
    int? id,
    required TenantRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final nameValidation = ValidationHelper.validateName(
      request.fullName,
      fieldName: 'Họ tên',
    );
    if (nameValidation != null) {
      onError(nameValidation);
      return;
    }

    final phoneValidation = ValidationHelper.validatePhone(request.phone);
    if (phoneValidation != null) {
      onError(phoneValidation);
      return;
    }

    final cccdValidation = ValidationHelper.validateCCCD(request.cccd);
    if (cccdValidation != null) {
      onError(cccdValidation);
      return;
    }

    final success = id == null
        ? await TenantApi.createTenant(request)
        : await TenantApi.updateTenant(id, request);

    success ? onSuccess() : onError(ErrorMessages.operationFailed);
  }

  static Future<void> deleteTenant(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await TenantApi.deleteTenant(id);
    success ? onSuccess() : onError(ErrorMessages.cannotDeleteTenant);
  }
}
