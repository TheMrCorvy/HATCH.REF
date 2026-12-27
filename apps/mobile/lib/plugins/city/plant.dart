import 'dart:math' as math;
import '../scene_art.dart';
import 'city_frame.dart';
import 'city_tones.dart';
import 'reactor_core.dart';

void drawPlant(SceneArt art) {
  final frame = art.city;
  if (frame.pan <= 0) return;
  art.canvas.translate(frame.pan - CityFrame.plantPan, 0);
  final t = frame.eat;
  // A striped vent, two flared cooling towers and their steam plumes.
  art.block(50, 117, 10, 94, ink);
  for (double y = 120; y < 180; y += 12) {
    art.block(52, y, 6, 6, bright);
  }
  _coolingTower(art, 53, 157, 13, t);
  _coolingTower(art, 24, 134, 17, t);
  art.block(0, 193, 71, 31, ink);
  art.block(0, 196, 66, 26, art.shade);
  for (double x = 2; x < 61; x += 7) {
    art.block(x, 200, 4, 5, bright);
    art.block(x, 212, 4, 10, ink);
  }
  // Return pipes run from the plant to the edge of the city.
  for (double y = 202; y < 224; y += 11) {
    art.block(101, y, CityFrame.plantPan - 101, 9, ink);
    art.block(101, y + 2, CityFrame.plantPan - 101, 2, sky);
    for (double x = 113; x < CityFrame.plantPan; x += 18) {
      art.block(x, y - 1, 4, 11, ink);
    }
  }
  // Loading bay and the open clamps below the lifted core.
  art.block(58, 190, 49, 34, ink);
  art.block(61, 193, 43, 28, art.mist);
  art.block(66, 197, 33, 24, ink);
  for (double x = 68; x < 98; x += 6) {
    art.block(x, 201, 3, 14, art.shade);
    art.block(x, 217, 3, 3, bright);
  }
  final gap = (5 * ease(t, .28, .35)).round();
  for (final side in [-1, 1]) {
    art.block(79 + side * (14.0 + gap), 181, 6, 9, ink);
  }
  drawReactorCore(art);
}

void _coolingTower(SceneArt a, double x, double y, double r, double time) {
  for (int i = 0; i < 6; i++) {
    final p = (time * 2.4 + i / 6) % 1;
    final dx = (p * p * 28).round();
    final w = (10 + 9 * math.sin(i + p * 2)).roundToDouble();
    a.bevel(
      x + dx - w,
      y - 6 - (42 * p).round(),
      w + 13,
      9,
      3,
      a.light.tone(163, 196),
    );
  }
  for (double row = 0; row < 65; row += 4) {
    final waist = (row - 21) / 30;
    final w = r - 3 + (waist * waist * 6).round();
    a.block(x - w, y + row, 2 * w, 4, ink);
    a.block(x - w + 3, y + row, w + 2, 4, a.mist);
    a.block(x - w + 5, y + row, 4, 4, bright);
  }
  a.block(x - r - 2, y - 2, 2 * r + 4, 8, ink);
  a.block(x - r, y, r + 4, 2, bright);
  a.bevel(x - 13, y + 24, 26, 26, 4, ink);
  a.bevel(x - 11, y + 26, 22, 22, 4, bright);
  trefoil(a, x, y + 37);
}
