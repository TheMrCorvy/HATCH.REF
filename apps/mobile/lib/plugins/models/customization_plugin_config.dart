import '../../models/identifiers.dart';
import '../../models/boot_message.dart';
import 'package:flutter/foundation.dart';
import 'manifest_fields.dart';

enum CustomizationCategory { furniture, clothing, skin, palette, bootMessage }

@immutable
class CustomizationPluginConfig {
  final String id;
  final BundleId? pluginId;
  final CustomizationCategory category;
  final String displayName;
  final int priceCredits;
  final bool isEnabled;
  final String? requiredStat;
  final Map<String, num> statModifiers;
  final Map<String, Object?> renderData;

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
      case null:
        return CustomizationCategory.palette;
      default:
        throw FormatException('Unknown customization category: $raw');
    }
  }

  factory CustomizationPluginConfig.fromJson(Map<String, Object?> json) {
    return CustomizationPluginConfig(
      id: json.identifier,
      pluginId: json.bundleId,
      category: _parseCategory(json.optional<String>('category')),
      displayName: json.displayName,
      priceCredits: json.integer('price_credits', fallback: 0),
      isEnabled: json.enabled,
      requiredStat: json.optional<String>('required_stat'),
      statModifiers: json.numbers('stat_modifiers'),
      renderData: json.fields('render_data'),
    );
  }
}

final class PaletteData {
  final PaletteId id;
  final String displayName;
  final Map<String, String> colors;
  PaletteData.fromConfig(CustomizationPluginConfig config)
    : id = PaletteId(config.id),
      displayName = config.displayName,
      colors = Map.unmodifiable({
        for (final e in config.renderData.entries)
          if (e.value case final String text) e.key: text,
      }) {
    if (config.category != CustomizationCategory.palette) {
      throw const FormatException('Expected palette');
    }
  }
}

final class BootPreset {
  final String displayName;
  final String message;
  BootPreset.fromConfig(CustomizationPluginConfig config)
    : displayName = config.displayName,
      message =
          config.renderData.optional<String>('message') ?? defaultBootMessage {
    if (config.category != CustomizationCategory.bootMessage) {
      throw const FormatException('Expected boot preset');
    }
  }
}
