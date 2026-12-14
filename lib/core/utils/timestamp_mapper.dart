/// Converts JSON ISO strings into local DateTime values.
DateTime dateTimeFromMap(Object? value, {DateTime? fallback}) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value) ?? fallback ?? DateTime(1970);
  }
  return fallback ?? DateTime(1970);
}

/// Stores DateTime values as ISO strings for local JSON persistence.
String dateTimeToMap(DateTime value) => value.toIso8601String();
