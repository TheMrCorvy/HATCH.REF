import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Bayer pixels stay square and aligned to the street below extra sky',
    () async {
      const width = 256;
      const height = 353;
      const frame = Rect.fromLTWH(0, 0, 256, 353);
      final input = PictureRecorder();
      final canvas = Canvas(input);
      for (int x = 0; x < width; x++) {
        canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), 0, 1, 353),
          Paint()..color = Color.fromARGB(255, x, x, x),
        );
      }
      final picture = input.endRecording();
      final source = await picture.toImage(width, height);
      picture.dispose();
      addTearDown(source.dispose);
      final program = await FragmentProgram.fromAsset(
        'assets/shaders/bayer_dither.frag',
      );
      final shader = program.fragmentShader();
      addTearDown(shader.dispose);
      const uniforms = <double>[
        width * 1.0,
        height * 1.0,
        1,
        1,
        1,
        1,
        0,
        0,
        0,
        1,
        0,
      ];
      for (final (index, value) in uniforms.indexed) {
        shader.setFloat(index, value);
      }
      shader.setImageSampler(0, source);
      final output = PictureRecorder();
      Canvas(output).drawRect(frame, Paint()..shader = shader);
      final rendered = output.endRecording();
      final result = await rendered.toImage(width, height);
      rendered.dispose();
      addTearDown(result.dispose);

      // Compare every pixel to a reference 4x4 matrix at the floor origin.
      const matrix = [
        [0, 8, 2, 10],
        [12, 4, 14, 6],
        [3, 11, 1, 9],
        [15, 7, 13, 5],
      ];
      final pixels = (await result.toByteData())!;
      for (int y = 0; y < height; y++) {
        final row = matrix[(y - height) % 4];
        for (int x = 0; x < width; x++) {
          final white = x * 16 > row[x % 4] * 255;
          final color = pixels.getUint32(4 * (y * width + x));
          if (color != (white ? 0xffffffff : 0x000000ff)) {
            fail('Unexpected Bayer pixel at ($x, $y) with value $color');
          }
        }
      }
    },
  );
}
