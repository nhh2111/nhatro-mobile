class ValidationHelper {
  static bool isEmpty(String? value) {
    return value == null || value.trim().isEmpty;
  }

  static String? validateName(String? value, {String fieldName = "Tên"}) {
    if (isEmpty(value)) {
      return "$fieldName không được để trống!";
    }
    if (value!.trim().length < 2) {
      return "$fieldName phải có ít nhất 2 ký tự!";
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (isEmpty(value)) {
      return "Email không được để trống!";
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value!)) {
      return "Email không hợp lệ!";
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (isEmpty(value)) {
      return "Số điện thoại không được để trống!";
    }
    if (!RegExp(
      r'^[0-9]{10,}$',
    ).hasMatch(value!.replaceAll(RegExp(r'[^\d]'), ''))) {
      return "Số điện thoại không hợp lệ!";
    }
    return null;
  }

  static String? validateCCCD(String? value) {
    if (isEmpty(value)) {
      return "CCCD không được để trống!";
    }
    if (value!.length < 9) {
      return "CCCD phải có ít nhất 9 ký tự!";
    }
    return null;
  }

  static String? validatePositiveNumber(
    num? value, {
    String fieldName = "Giá trị",
  }) {
    if (value == null || value <= 0) {
      return "$fieldName phải lớn hơn 0!";
    }
    return null;
  }

  static String? validateIdRequired(int? value, {String fieldName = "Mục"}) {
    if (value == null || value <= 0) {
      return "Vui lòng chọn $fieldName!";
    }
    return null;
  }

  static String? validateMultiple(Map<String, dynamic> fields) {
    for (var entry in fields.entries) {
      if (isEmpty(entry.value?.toString())) {
        return "${entry.key} không được để trống!";
      }
    }
    return null;
  }
}
