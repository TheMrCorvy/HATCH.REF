import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/theme/app_palette.dart';

void main() {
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
        });
    expect(palette.background, const Color(0xffabcdef));
    expect(palette.surface, palette.background);
    expect(palette.foreground, AppPalette.classicKhaki.foreground);
    expect(palette.accent, AppPalette.classicKhaki.accent);
    expect(palette.disabled, const Color(0x80123456));
  });
}
