import '../../models/identifiers.dart';
import 'package:flutter/foundation.dart';
import 'manifest_fields.dart';

@immutable
class PluginBundleConfig {
  final BundleId id;
  final String displayName;
  final String? description;
  final bool isEnabled;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final Map<String, Object?> metadata;

  const PluginBundleConfig({
    required this.id,
    required this.displayName,
    this.description,
    this.isEnabled = true,
    this.validFrom,
    this.validUntil,
    this.metadata = const {},
  });

  factory PluginBundleConfig.fromJson(Map<String, Object?> json) {
    return PluginBundleConfig(
      id: BundleId(json.identifier),
      displayName: json.displayName,
      description: json.optional<String>('description'),
      isEnabled: json.enabled,
      validFrom: json.date('valid_from'),
      validUntil: json.date('valid_until'),
      metadata: json.fields('metadata'),
    );
  }
}
