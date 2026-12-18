import '../models/manifest_fields.dart';
import '../../core/theme/app_palette.dart';
import '../models/customization_plugin_config.dart';

class GenericCustomizationRenderer {
  /// Resolves an [AppPalette] from a `PALETTE` [CustomizationPluginConfig],
  /// falling back to [AppPalette.classicKhaki] if not found.
  static AppPalette resolvePalette({
    required String activePaletteId,
    required List<CustomizationPluginConfig> palettePlugins,
  }) {
    for (final plugin in palettePlugins) {
      if (plugin.id == activePaletteId &&
          plugin.category == CustomizationCategory.palette) {
        return AppPalette.fromPluginRenderData(
          id: plugin.id,
          displayName: plugin.displayName,
          renderData: plugin.renderData,
        );
      }
    }

    for (final preset in AppPalette.builtInPresets) {
      if (preset.id == activePaletteId) return preset;
    }

    return AppPalette.classicKhaki;
  }

  /// Resolves the boot message string from a `BOOT_MESSAGE` plugin config.
  static String resolveBootMessage(CustomizationPluginConfig config) {
    return config.renderData.optional<String>('message') ??
        'INITIALIZING VIRTUAL HABITAT... TITAN SPECIMEN OBSERVED.';
  }
}
