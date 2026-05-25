class ErrorMessages {
  static const String operationFailed =
      "Thao tác thất bại, vui lòng kiểm tra lại quyền hoặc kết nối.";
  static const String connectionError = "Lỗi kết nối, vui lòng kiểm tra mạng!";
  static const String invalidData = "Dữ liệu không hợp lệ!";

  static const String cannotDeleteHouse =
      "Không thể xóa khu trọ này. Đảm bảo đã xóa hết phòng bên trong!";
  static const String cannotDeleteRoom =
      "Không thể xóa phòng. Đảm bảo phòng này đang trống và không nợ hóa đơn!";
  static const String cannotDeleteTenant =
      "Lỗi! Chỉ Chủ trọ mới có quyền xóa hoặc Khách này đang có hợp đồng chưa thanh lý.";

  static const String fieldRequired = "trường này là bắt buộc!";
  static const String invalidEmail = "Email không hợp lệ!";
  static const String invalidPhone = "Số điện thoại không hợp lệ!";
  static const String invalidCCCD = "CCCD không hợp lệ!";

  static const String createSuccess = "Tạo mới thành công!";
  static const String updateSuccess = "Cập nhật thành công!";
  static const String deleteSuccess = "Xóa thành công!";
}

class SuccessStatusCodes {
  static const int ok = 200;
  static const int created = 201;

  static bool isSuccess(int code) => code == ok || code == created;
}

class ApiEndpoints {
  static const String houses = '/houses';
  static const String rooms = '/rooms';
  static const String tenants = '/tenants';
  static const String services = '/services';
  static const String contracts = '/contracts';
  static const String invoices = '/invoices';
  static const String tasks = '/tasks';
  static const String users = '/users';
  static const String transactions = '/transactions';
  static const String meterReadings = '/meter-readings';
}

class PaginationDefaults {
  static const int defaultPage = 1;
  static const int defaultPageSize = 100;

  static String getPageQuery({
    int page = defaultPage,
    int pageSize = defaultPageSize,
  }) {
    return '?page=$page&pageSize=$pageSize';
  }
}
