import '../scene_art.dart';
import 'sky_tones.dart';
import '../../core/sprite_engine/room_lighting.dart';

void drawDisc(SceneArt art) {
  final scale = (art.visibleHeight / RoomLighting.horizonY).clamp(0.0, 1.0);
  final centerY = (art.light.y * scale).roundToDouble();
  for (final (row, radius)
      in const <double>[
        8,
        13,
        17,
        20,
        22,
        23,
        24,
        25,
        25,
        24,
        23,
        22,
        20,
        17,
        13,
        8,
      ].indexed) {
    art.block(
      art.light.x - radius,
      centerY - 24 + row * 3,
      radius * 2,
      art.light.isDay && row > 8 ? 2 : 3,
      art.disc,
    );
  }
  if (art.light.isDay) return;
  for (final (row, radius)
      in const <double>[
        6,
        11,
        14,
        17,
        19,
        20,
        21,
        21,
        20,
        19,
        17,
        14,
        11,
        6,
      ].indexed) {
    art.block(
      art.light.x + 10 - radius,
      centerY - 25 + row * 3,
      radius * 2,
      3,
      art.light.sky,
    );
  }
}
