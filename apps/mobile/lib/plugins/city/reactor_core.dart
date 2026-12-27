import 'dart:math' as math;
import '../scene_art.dart';
import 'city_frame.dart';
import 'city_tones.dart';

void trefoil(SceneArt a, double x, double y) {
  for (var i = 0; i < 8; i++) {
    final end = math.sqrt(100 - i * i).round();
    final start = math.max(1, (i * .58).round());
    final w = (end - start).toDouble();
    a.block(x - end, y - i - 1, w, 1, ink);
    a.block(x + start, y - i - 1, w, 1, ink);
    a.block(x - start, y + i, 2.0 * start, 1, ink);
  }
  a.bevel(x - 4, y - 4, 8, 8, 2, bright);
  a.bevel(x - 2, y - 2, 4, 4, 1, ink);
}

void drawReactorCore(SceneArt a) {
  final t = a.city.eat;
  if (t >= .54) return;
  final lift = a.city.lift;
  final gulp = ease(t, .48, .54);
  final x = 82 + (17 * lift + 12 * gulp).roundToDouble();
  final y = 176 - (22 * lift + 6 * math.sin(lift * math.pi)).roundToDouble();
  final w = (12 * (1 - gulp)).roundToDouble();
  final h = (14 * (1 - gulp)).roundToDouble();
  if (w < 5) return;
  a.bevel(x - w - 2, y - h - 2, w * 2 + 4, h * 2 + 4, 5, bright);
  a.bevel(x - w, y - h, w * 2, h * 2, 3, ink);
  a.block(x - w + 2, y - h + 5, w * 2 - 4, h * 2 - 10, bright);
  if (w >= 11) {
    // A glowing fuel rod suspended between metal end caps.
    a.block(x - 5, y - 9, 10, 18, ink);
    a.block(x - 3, y - 8, 6, 16, sky);
    a.block(x - 2, y - 7, 4, 14, bright);
    for (final sign in [-1, 1]) {
      a.block(x - 6, y + sign * 11 - 1, 12, 2, a.shade);
    }
  }
  // Glints alternate around the fuel capsule as it rises.
  for (var i = 0; i < 5; i++) {
    final angle = i * 2.5 + t * 3;
    final dx = x + (19 * math.cos(angle)).round();
    final dy = y + (20 * math.sin(angle)).round();
    final size = 1 + (1 + math.sin(t * 37 + i * 4)).round();
    a.block(dx - size, dy - 1, 2.0 * size, 2, ink);
    a.block(dx - 1, dy - size, 2, 2.0 * size, ink);
    a.block(dx - 1, dy - 1, 2, 2, bright);
  }
}
