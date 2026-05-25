import '../models/models.dart';
import '../dto/contract_dto.dart';
import '../services/contract_api.dart';
import '../utils/search_pagination_utils.dart';

class ContractController {
  static Future<ContractPaginationResult> fetchContracts({
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async => await ContractApi.getContracts(
    page: page,
    pageSize: pageSize,
    search: search,
  );

  static Future<List<Contract>> fetchAllContracts() async =>
      await ContractApi.getAllContracts();

  static Future<void> createContract({
    required ContractRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (request.roomId <= 0 || request.tenantId <= 0) {
      onError("Vui lòng chọn Phòng và Khách thuê!");
      return;
    }
    if (request.startDate.isEmpty || request.endDate.isEmpty) {
      onError("Thời hạn hợp đồng không được để trống!");
      return;
    }
    if (request.depositAmount < 0) {
      onError("Tiền cọc không hợp lệ!");
      return;
    }

    final success = await ContractApi.createContract(request);
    success
        ? onSuccess()
        : onError("Tạo hợp đồng thất bại. Có thể phòng này đã có người thuê!");
  }

  static Future<void> terminateContract(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await ContractApi.terminateContract(id);
    success ? onSuccess() : onError("Không thể thanh lý hợp đồng lúc này.");
  }
}
