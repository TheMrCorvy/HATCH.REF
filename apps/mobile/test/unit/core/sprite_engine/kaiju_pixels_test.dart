import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_pixels.dart';

void main() {
  for (final type in ['pipscale', 'boltbud']) {
    test('$type keeps its original snout, eye and armor', () async {
      final recorder = PictureRecorder();
      const scales = Color(0xff505050);
      const steel = Color(0xffa0a0a0);
      KaijuPixels(Canvas(recorder), type, scale: scales, silver: steel).draw();
      final picture = recorder.endRecording();
      final image = await picture.toImage(128, 128);
      picture.dispose();
      final pixels = (await image.toByteData())!;
      image.dispose();

      // Sample the original resting profile in raw RGBA byte order.
      int rgba(int x, int y) => pixels.getUint32(4 * (128 * y + x));
      final armored = type == 'boltbud';
      expect(rgba(11, 28), 0); // Clear just ahead of the snout.
      expect(rgba(12, 28), 0x000000ff);
      expect(rgba(21, 27), 0xffffffff); // Nostril.
      expect(rgba(33, 23), 0xffffffff); // Eye.
      expect(rgba(45, 23), armored ? 0xffffffff : 0x000000ff);
      expect(rgba(43, 8), armored ? 0xa0a0a0ff : 0); // Steel crown.
      expect(rgba(39, 15), armored ? 0xa0a0a0ff : 0x505050ff);
      expect(rgba(69, 23), armored ? 0xa0a0a0ff : 0x505050ff); // Plate.
    });
  }
}
