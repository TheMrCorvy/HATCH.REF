import 'package:flutter/foundation.dart';

enum CustomizationCategory { furniture, clothing, skin, palette, bootMessage }

@immutable
class CustomizationPluginConfig {
  final String id;
  final String? pluginId;
  final CustomizationCategory category;
  final String displayName;
  final int priceCredits;
  final bool isEnabled;
  final String? requiredStat;
  final Map<String, num> statModifiers;
  final Map<String, dynamic> renderData;

  const CustomizationPluginConfig({
    required this.id,
    this.pluginId,
    required this.category,
    required this.displayName,
    this.priceCredits = 0,
    this.isEnabled = true,
    this.requiredStat,
    this.statModifiers = const {},
    this.renderData = const {},
  });

  static CustomizationCategory _parseCategory(String? raw) {
    switch (raw?.toUpperCase()) {
      case 'FURNITURE':
        return CustomizationCategory.furniture;
      case 'CLOTHING':
        return CustomizationCategory.clothing;
      case 'SKIN':
        return CustomizationCategory.skin;
      case 'BOOT_MESSAGE':
        return CustomizationCategory.bootMessage;
      case 'PALETTE':
      default:
        return CustomizationCategory.palette;
    }
  }

  factory CustomizationPluginConfig.fromJson(Map<String, dynamic> json) {
    final rawMods = json['stat_modifiers'] as Map?;
    return CustomizationPluginConfig(
      id: json['id'] as String,
      pluginId: json['plugin_id'] as String?,
      category: _parseCategory(json['category'] as String?),
      displayName: (json['display_name'] as String?) ?? (json['id'] as String),
      priceCredits: (json['price_credits'] as num?)?.toInt() ?? 0,
      isEnabled: json['is_enabled'] != false,
      requiredStat: json['required_stat'] as String?,
      statModifiers: rawMods != null
          ? rawMods.map((k, v) => MapEntry(k.toString(), v as num))
          : const {},
      renderData: json['render_data'] is Map
          ? Map<String, dynamic>.from(json['render_data'] as Map)
          : const {},
    );
  }
}
