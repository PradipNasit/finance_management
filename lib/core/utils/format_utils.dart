import 'package:intl/intl.dart';

class FormatUtils {
  static final NumberFormat currency = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
  static final DateFormat shortDate = DateFormat('dd MMM, yyyy');
  static final DateFormat shortDateTime = DateFormat('dd MMM, yyyy • hh:mm a');
}

