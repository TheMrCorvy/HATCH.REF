extension ManifestFields on Map<String, Object?> {
  T? optional<T extends Object>(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is T) return value;
    throw FormatException('Expected $T for $key');
  }

  String get identifier =>
      optional<String>('id') ??
      (throw const FormatException('Missing plugin id'));

  String get displayName => optional<String>('display_name') ?? identifier;

  bool get enabled => optional<bool>('is_enabled') ?? true;

  DateTime? date(String key) {
    final value = optional<String>(key);
    return value == null ? null : DateTime.parse(value);
  }

  num? number(String key) {
    final value = optional<num>(key);
    if (value != null && !value.isFinite) {
      throw FormatException('Expected a finite number for $key');
    }
    return value;
  }

  int integer(String key, {int fallback = 0}) =>
      number(key)?.toInt() ?? fallback;

  double decimal(String key, {double fallback = 0}) =>
      number(key)?.toDouble() ?? fallback;

  Map<String, Object?> fields(String key) =>
      manifestObject(this[key] ?? const <String, Object?>{}, key);

  Map<String, num> numbers(String key) {
    final values = fields(key);
    return Map.unmodifiable(values.map((name, _) => MapEntry(name,
        values.number(name) ?? (throw FormatException('Missing $key.$name')))));
  }

  List<Object?> items(String key) => optional<List<Object?>>(key) ?? const [];

  List<T> records<T>(String key, T Function(Map<String, Object?>) parse) =>
      List.unmodifiable(
          items(key).map((entry) => parse(manifestObject(entry, key))));
}

Map<String, Object?> manifestObject(Object? value, String key) {
  if (value is! Map<Object?, Object?> ||
      value.keys.any((key) => key is! String)) {
    throw FormatException('Expected an object for $key');
  }
  return Map<String, Object?>.unmodifiable(value);
}
