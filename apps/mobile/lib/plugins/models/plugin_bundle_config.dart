import 'package:flutter/foundation.dart';

@immutable
class PluginBundleConfig {
  final String id;
  final String displayName;
  final String? description;
  final bool isEnabled;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final Map<String, dynamic> metadata;

  const PluginBundleConfig({
    required this.id,
    required this.displayName,
    this.description,
    this.isEnabled = true,
    this.validFrom,
    this.validUntil,
    this.metadata = const {},
  });

  factory PluginBundleConfig.fromJson(Map<String, dynamic> json) {
    return PluginBundleConfig(
      id: json['id'] as String,
      displayName: (json['display_name'] as String?) ?? (json['id'] as String),
      description: json['description'] as String?,
      isEnabled: json['is_enabled'] != false,
      validFrom: json['valid_from'] != null
          ? DateTime.tryParse(json['valid_from'] as String)
          : null,
      validUntil: json['valid_until'] != null
          ? DateTime.tryParse(json['valid_until'] as String)
          : null,
      metadata: json['metadata'] is Map
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : const {},
    );
  }
}
