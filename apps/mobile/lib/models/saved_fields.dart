extension SavedFields on Map<String, Object?> {
  int? integer(String key) {
    final value = this[key];
    return value is num && value.isFinite ? value.toInt() : null;
  }

  String? text(String key) {
    final value = this[key];
    return value is String ? value : null;
  }
}
