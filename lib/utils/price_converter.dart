import 'package:intl/intl.dart';

class PriceConverter {

  static String convert(price) {
    return '₹ ${double.parse('$price').toStringAsFixed(2)}';
  }

  static String convertRound(price) {
    return '₹ ${double.parse('$price').toInt()}';
  }

  static String convertToNumberFormat(num price) {
    final format = NumberFormat("#,##,##,##0.00", "en_IN");
    return '₹ ${format.format(price)}';
  }
}