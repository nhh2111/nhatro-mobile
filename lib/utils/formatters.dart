import 'package:intl/intl.dart';

class Formatters {
  static String currency(num amount) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(amount);
  }

  static String date(DateTime value, {String pattern = 'dd/MM/yyyy'}) {
    return DateFormat(pattern, 'vi_VN').format(value);
  }

  static String shortDate(DateTime value) {
    return date(value, pattern: 'dd/MM');
  }

  static String formatDate(DateTime? date) {
    if (date == null) return "N/A";
    return DateFormat('dd/MM/yyyy HH:mm', 'vi_VN').format(date);
  }
}
