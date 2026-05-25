import '../models/models.dart';
import '../dto/invoice_dto.dart';
import '../services/invoice_api.dart';
import '../utils/search_pagination_utils.dart';

class InvoiceController {
  static Future<InvoicePaginationResult> fetchInvoices({
    String? monthYear,
    int page = 1,
    int pageSize = 10,
    String search = '',
  }) async => await InvoiceApi.getInvoices(
    monthYear: monthYear,
    page: page,
    pageSize: pageSize,
    search: search,
  );

  static Future<List<Invoice>> fetchAllInvoices() async =>
      await InvoiceApi.getAllInvoices();

  static Future<void> generateAutoInvoices({
    required String monthYear,
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (monthYear.isEmpty) {
      onError("Vui lòng chọn tháng/năm cần tính tiền.");
      return;
    }

    final success = await InvoiceApi.generateInvoices(
      GenerateInvoiceRequest(monthYear: monthYear),
    );
    success
        ? onSuccess()
        : onError(
            "Lỗi khi tự động tính tiền. Vui lòng đảm bảo bạn đã chốt số điện nước!",
          );
  }

  static Future<void> pay(
    int invoiceId,
    double amount, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    if (amount <= 0) {
      onError("Số tiền thu phải lớn hơn 0");
      return;
    }

    final success = await InvoiceApi.payInvoice(
      PayInvoiceRequest(invoiceId: invoiceId, amount: amount),
    );
    success ? onSuccess() : onError("Thu tiền thất bại, vui lòng thử lại sau.");
  }

  static Future<void> delete(
    int id, {
    required Function() onSuccess,
    required Function(String) onError,
  }) async {
    final success = await InvoiceApi.deleteInvoice(id);
    success ? onSuccess() : onError("Không thể xóa hóa đơn đã thanh toán.");
  }
}
