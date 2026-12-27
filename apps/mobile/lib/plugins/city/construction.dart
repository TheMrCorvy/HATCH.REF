import 'dart:math' as math;
import '../scene_art.dart';
import 'city_frame.dart';
import 'city_tones.dart';
import 'towers.dart';
import 'work_crew.dart';

void drawConstruction(SceneArt art) {
  final damage = art.city.damage;
  if (damage == null) return;
  art.canvas.translate(art.city.pan, 0);
  for (final (x, width, h) in cityTowers) {
    final center = x + width / 2;
    final t = damage.seconds - damage.arrival(x);
    if (t > 0 && t < 1.76) {
      _debris(art, center, h * damage.beforeHit(x), t);
    }
    final intact = damage.intact(x);
    if (intact < 1) {
      final depth = (1 - intact) * (1 - ease(damage.repair, .08, .5));
      _rubble(art, x, width, depth);
    }
  }
  if (damage.repair > 0) drawCrew(art, damage);
}

void _rubble(SceneArt a, double x, double w, double depth) {
  if (depth <= 0) return;
  for (var i = -1; i < w / 4 + 2; i++) {
    final h = ((5 + (i * 5 + x) % 15) * depth).roundToDouble();
    final dx = x + i * 4;
    a.block(dx, base - h, 7, h, ink);
    if (h > 5) a.block(dx + 2, base - h + 2, 3, 3, sky);
    if (h > 10) a.block(dx, base - 7, 5, 3, a.shade);
  }
}

void _debris(SceneArt a, double x, double height, double t) {
  // Dust blooms follow the falling facade. Larger pieces move ballistically.
  for (int i = 0; i < 4; i++) {
    final seed = (x * 7 + i * 17) % 23;
    final p = portion(t, .25 + i * .08, 1.15 + i * .13 + seed * .009);
    final r = (math.sin(p * math.pi) * (10 + seed * .5)).roundToDouble();
    if (r < 3) continue;
    final dx = x + (i - 2) * 7 + (p * p * 22).round();
    final y = base - (p * (22 + i * 9 + seed)).round();
    a.bevel(dx - r, y - r, r * 2, r * 2, r / 3, a.shade);
    a.bevel(dx - r + 3, y - r, r, r, r / 4, a.mist);
  }
  for (var i = 0; i < 9; i++) {
    final u = t - i * .016;
    if (u < 0 || u > 1.13) continue;
    final dx = x + (((i * 43 + x) % 147 - 73) * u).round();
    final y = base - height + (u * (240 * u - (i * 31 % 95 + 61))).round();
    if (y >= base - 3) continue;
    final w = 2.0 + i % 4;
    a.block(dx - 1, y - 1, w + 2, w + 2, bright);
    a.block(dx, y, w, w, ink);
  }
}
