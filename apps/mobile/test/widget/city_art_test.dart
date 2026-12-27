import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_pixels.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/room_lighting.dart';
import 'package:tamagotchi_mobile/plugins/city/city_frame.dart';
import 'package:tamagotchi_mobile/plugins/city/city_scene_renderer.dart';

Future<Uint8List> _pixels(void Function(Canvas) draw) async {
  final recorder = PictureRecorder();
  draw(Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(256, 256);
  picture.dispose();
  final pixels = await image.toByteData();
  image.dispose();
  return pixels!.buffer.asUint8List();
}

void main() {
  test(
    'a beam crosses the street with a bright center and clears at cutoff',
    () async {
      Future<Uint8List> blast(double t) => _pixels((canvas) {
        final frame = CityFrame(play: t);
        canvas.translate(64 + frame.offset, 116);
        KaijuPixels(
          canvas,
          'pipscale',
          scale: const Color(0xff505050),
          silver: const Color(0xffa0a0a0),
        ).draw(city: frame);
      });
      final firing = await blast(.45);
      final released = await blast(.82);
      for (final x in [55, 75, 95]) {
        final ray = <int>[];
        for (var y = 100; y < 225; y++) {
          final i = (y * 256 + x) * 4;
          if (firing[i + 3] > 0) ray.add(firing[i]);
          expect(released[i + 3], 0);
        }
        expect(ray.where((v) => v == 255).length, greaterThan(6));
        expect(ray, contains(0));
      }
    },
  );

  for (final minute in [0, 720]) {
    test(
      'plant and repair leave every street pixel intact at minute $minute',
      () async {
        Future<Uint8List> paint(CityFrame frame) => _pixels(
          (canvas) => CitySceneRenderer.render(
            canvas,
            RoomLighting.at(minute),
            frame: frame,
          ),
        );
        final normal = await paint(const CityFrame());
        final plant = await paint(const CityFrame(eat: .32));
        final empty = await paint(const CityFrame(eat: .59));
        // The capsule is gone from its cradle after the bite.
        const core = (176 * 256 + 78) * 4;
        expect(plant[core], isNot(empty[core]));
        expect(await paint(const CityFrame(eat: 1)), orderedEquals(normal));
        var time = Duration.zero;
        final city = CityTimeline(10000, clock: () => time);
        city.sample('playing', 1, .3);
        time = const Duration(milliseconds: 1780);
        final rubble = await paint(city.sample('idle', 1, 1));
        // Both tall towers disappear, but the street remains.
        for (final x in [20, 196]) {
          final tower = (137 * 256 + x) * 4;
          expect(rubble[tower], isNot(normal[tower]));
        }
        const curb = 224 * 256 * 4;
        expect(rubble.sublist(curb), orderedEquals(normal.sublist(curb)));
        time = const Duration(milliseconds: 11800);
        expect(await paint(city.sample('idle', 1, 1)), orderedEquals(normal));
      },
    );
  }
}
