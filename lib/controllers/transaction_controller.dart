import '../dto/transaction_dto.dart';
import '../services/transaction_api.dart';

class TransactionController {
  static Future<TransactionPagedResult> fetchTransactions({
    int page = 1,
    int pageSize = 10,
    String search = '',
    String monthYear = '',
  }) async {
    return await TransactionApi.getTransactions(
      page: page,
      pageSize: pageSize,
      search: search,
      monthYear: monthYear,
    );
  }

  static Future<void> saveTransaction({
    int? id,
    required TransactionRequest request,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (request.amount <= 0) {
      onError("Số tiền giao dịch phải lớn hơn 0!");
      return;
    }
    if (request.category.trim().isEmpty) {
      onError("Vui lòng nhập hạng mục (Ví dụ: Tiền điện, Sửa ống nước...)");
      return;
    }

    bool success;
    if (id == null) {
      success = await TransactionApi.createTransaction(request);
    } else {
      success = await TransactionApi.updateTransaction(id, request);
    }

    success
        ? onSuccess()
        : onError(
            "Lưu giao dịch thất bại. Vui lòng kiểm tra quyền hoặc kết nối mạng.",
          );
  }

  static Future<void> deleteTransaction(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await TransactionApi.deleteTransaction(id);
    success ? onSuccess() : onError("Không thể xóa giao dịch này.");
  }
}
