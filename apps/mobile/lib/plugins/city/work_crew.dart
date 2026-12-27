import 'dart:math' as math;
import '../scene_art.dart';
import 'city_frame.dart';
import 'city_tones.dart';
import 'towers.dart';

void drawCrew(SceneArt a, CityDamage site) {
  final p = site.repair;
  final cycle = site.seconds * math.pi;
  // Slide in from outside the block and keep the hook above the work decks.
  final visible = ease(p, 0, .09) - ease(p, .82, 1);
  if (visible > 0) {
    _crane(a, 7, 1, cycle, visible, p);
    _crane(a, 247, -1, cycle + 2, visible, p);
  }
  for (final (x, w, h) in cityTowers) {
    if (w < 20 && x != 58) continue;
    final built = site.intact(x);
    if (built > .96) continue;
    final roof = base - math.max(11.0, (built * roofHeight(h)).roundToDouble());
    final dx = x + (w / 2 - 3 + 3 * math.sin(cycle + x)).round();
    // Support the deck while the crew fits the antenna above the roof.
    if (roof < base - h) {
      final gap = base - h - roof;
      a.block(x + 1, roof, 2, gap, ink);
      a.block(x + w - 3, roof, 2, gap, ink);
      if (gap > 8) a.block(x + 1, roof + 7, w - 2, 2, ink);
    }
    a.block(x - 3, roof - 3, w + 6, 4, ink);
    a.block(x - 3, roof - 2, w + 6, 1, bright);
    _worker(a, dx, roof - 3, cycle + x);
  }
}

void _crane(
  SceneArt a,
  double x,
  double side,
  double cycle,
  double visible,
  double p,
) {
  a.canvas.save();
  a.canvas.translate(x - side * (74 * (1 - visible)).round(), base);
  a.canvas.scale(side, 1);
  final top = -(85 + 115 * ease(p, .04, .78)).roundToDouble();
  a.block(-4, top, 9, -top, ink);
  for (var y = top + 8; y < -6; y += 8) {
    a.block(-2, y, 5, 6, bright);
    a.block(-2, y, 2, 3, ink);
    a.block(1, y + 3, 2, 3, ink);
  }
  a.block(-6, top, 69, 6, ink);
  for (double dx = 6; dx < 58; dx += 7) {
    a.block(dx, top + 2, 4, 2, bright);
  }
  a.block(-6, top - 9, 15, 15, ink);
  a.block(-3, top - 6, 9, 6, bright);
  final trolley = 35 + (14 * math.sin(cycle * .5)).roundToDouble();
  final cable = 12 + (8 * (1 + math.cos(cycle))).roundToDouble();
  a.block(trolley - 4, top + 5, 9, 4, ink);
  a.block(trolley, top + 6, 2, cable, ink);
  a.block(trolley - 12, top + cable + 5, 26, 7, ink);
  a.block(trolley - 9, top + cable + 8, 20, 1, bright);
  a.canvas.restore();
}

void _worker(SceneArt a, double x, double y, double cycle) {
  final swing = math.sin(cycle * 4);
  final hammer = (swing * 6).roundToDouble();
  final head = y - 19 + (swing > .3 ? 2 : 0);
  a.block(x - 5, y - 10, 4, 10, ink);
  a.block(x + 1, y - 10, 4, 10, ink);
  a.block(x - 5, head + 5, 10, 8, ink);
  a.block(x - 3, head + 8, 6, 2, bright);
  a.block(x - 5, head, 10, 7, ink);
  a.block(x, head + 2, 4, 3, bright);
  // Hard hat, brim, tool handle, hammer head.
  a.bevel(x - 6, head - 5, 12, 7, 2, ink);
  a.block(x - 4, head - 3, 8, 3, bright);
  a.block(x - 7, head - 1, 15, 3, ink);
  a.block(x - 5, head - 1, 11, 1, bright);
  a.block(x + 4, y - 10, 5, 3, ink);
  a.block(x + 8, y - 10 + math.min(0, hammer), 2, hammer.abs() + 3, ink);
  a.block(x + 6, y - 11 + hammer, 7, 4, ink);
  if (swing > .75) {
    a.block(x + 14, y - 7, 3, 3, bright);
    a.block(x + 18, y - 11, 2, 2, ink);
  }
}
