import '../../models/identifiers.dart';
import '../../core/theme/app_palette.dart';
import '../models/customization_plugin_config.dart';

class GenericCustomizationRenderer {
  /// Resolves an [AppPalette] from a `PALETTE` [CustomizationPluginConfig],
  /// falling back to [AppPalette.classicKhaki] if not found.
  static AppPalette resolvePalette({
    required PaletteId activePaletteId,
    required List<PaletteData> palettePlugins,
  }) {
    for (final plugin in palettePlugins) {
      if (plugin.id == activePaletteId) {
        return AppPalette.fromPluginRenderData(
          id: plugin.id.value,
          displayName: plugin.displayName,
          renderData: plugin.colors,
        );
      }
    }

    for (final preset in AppPalette.builtInPresets) {
      if (preset.id == activePaletteId.value) return preset;
    }

    return AppPalette.classicKhaki;
  }
}
