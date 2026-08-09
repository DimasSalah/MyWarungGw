import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter._();

  static const _locale = 'id_ID';

  static Future<void> initialize() => initializeDateFormatting(_locale);

  static String formatDateTime(DateTime value) {
    return DateFormat('d MMM yyyy, HH:mm', _locale).format(value.toLocal());
  }
}
