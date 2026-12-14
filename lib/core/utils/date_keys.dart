import 'package:intl/intl.dart';

/// Local-time date helpers used by meal ranges and local day keys.
abstract final class DateKeys {
  static final _dayFormat = DateFormat('yyyy-MM-dd');

  static String forDate(DateTime date) =>
      _dayFormat.format(DateTime(date.year, date.month, date.day));

  static DateTime fromKey(String key) =>
      DateTime.tryParse('$key 00:00:00') ?? DateTime.now();
}
