import '../../models/identifiers.dart';

T decodeAt<T>(String path, T Function() read) {
  try {
    return read();
  } on FormatException catch (error) {
    throw FormatException('$path.${error.message}');
  }
}

extension ManifestFields on Map<String, Object?> {
  T? optional<T extends Object>(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is T) return value;
    throw FormatException('$key must be $T');
  }

  String get identifier => requiredText('id');

  String requiredText(String key) {
    final value = optional<String>(key);
    if (value == null || value.trim().isEmpty) {
      throw FormatException('$key must be a nonempty string');
    }
    return value;
  }

  BundleId? get bundleId =>
      this['plugin_id'] == null ? null : BundleId(requiredText('plugin_id'));

  String get displayName => optional<String>('display_name') ?? identifier;

  bool get enabled => optional<bool>('is_enabled') ?? true;

  DateTime? date(String key) {
    final value = optional<String>(key);
    return value == null
        ? null
        : DateTime.tryParse(value) ??
            (throw FormatException('$key must be a timestamp'));
  }

  num? number(String key) {
    final value = optional<num>(key);
    if (value != null && !value.isFinite) {
      throw FormatException('$key must be finite');
    }
    return value;
  }

  int integer(String key, {int fallback = 0}) {
    final value = number(key);
    if (value == null) return fallback;
    if (value != value.toInt()) {
      throw FormatException('$key must be a whole number');
    }
    return value.toInt();
  }

  double decimal(String key, {double fallback = 0}) =>
      number(key)?.toDouble() ?? fallback;

  Map<String, Object?> fields(String key) =>
      manifestObject(this[key] ?? const <String, Object?>{}, key);

  Map<String, num> numbers(String key) {
    final values = fields(key);
    return Map.unmodifiable(
      values.map(
        (name, _) => MapEntry(
          name,
          values.number(name) ?? (throw FormatException('Missing $key.$name')),
        ),
      ),
    );
  }

  List<Object?> items(String key) => optional<List<Object?>>(key) ?? const [];

  List<T> records<T>(String key, T Function(Map<String, Object?>) parse) =>
      List.unmodifiable([
        for (final (i, entry) in items(key).indexed)
          decodeAt('$key[$i]', () => parse(manifestObject(entry, 'record'))),
      ]);
}

Map<String, Object?> manifestObject(Object? value, String key) {
  if (value is! Map<Object?, Object?> ||
      value.keys.any((key) => key is! String)) {
    throw FormatException('Expected an object for $key');
  }
  return Map<String, Object?>.unmodifiable({
    for (final entry in value.entries)
      entry.key as String: _freeze(entry.value, key),
  });
}

Object? _freeze(Object? value, String key) => switch (value) {
  List<Object?> items => List<Object?>.unmodifiable(
    items.map((item) => _freeze(item, key)),
  ),
  Map<Object?, Object?> map => manifestObject(map, key),
  _ => value,
};
