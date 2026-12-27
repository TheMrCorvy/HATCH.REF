import 'dart:ui';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/plugins/executors/generic_customization_renderer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/theme/app_palette.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'alternate palette ink, accent and alerts remain legible on both fills',
    () async {
      final options = (await PluginRegistry().loadBundledManifest()).palettes;
      expect(options, hasLength(4));
      for (final data in options) {
        final actual = GenericCustomizationRenderer.resolvePalette(
          activePaletteId: data.id,
          palettePlugins: options,
        );
        final fallback = GenericCustomizationRenderer.resolvePalette(
          activePaletteId: data.id,
          palettePlugins: const [],
        );
        List<Color> colors(AppPalette p) => [
          p.background,
          p.foreground,
          p.surface,
          p.accent,
          p.emergency,
          p.disabled,
        ];
        expect(colors(actual), colors(fallback));
        if (data.id.value == AppPalette.classicKhaki.id) continue;
        for (final fill in [actual.background, actual.surface]) {
          for (final ink in [
            actual.foreground,
            actual.accent,
            actual.emergency,
          ]) {
            final contrast =
                (fill.computeLuminance() + .05) /
                (ink.computeLuminance() + .05);
            expect(
              contrast,
              greaterThanOrEqualTo(4.5),
              reason: actual.displayName,
            );
          }
        }
      }
    },
  );
  test('invalid palette tokens fall back independently', () {
    final palette = AppPalette.fromPluginRenderData(
      id: 'test',
      displayName: 'Test',
      renderData: const {
        'uColorLight': '#abcdef',
        'uColorDark': 12,
        'surface': '#FFF',
        'accent': '12#3456',
        'disabled': '0x80123456',
      },
    );
    expect(palette.background, const Color(0xffabcdef));
    expect(palette.surface, palette.background);
    expect(palette.foreground, AppPalette.classicKhaki.foreground);
    expect(palette.accent, AppPalette.classicKhaki.accent);
    expect(palette.disabled, const Color(0x80123456));
  });
}
