import 'package:intl/intl.dart';

class DateFormatter {
  static String short(DateTime date) => DateFormat('dd MMM yyyy, HH:mm').format(date.toLocal());
}
