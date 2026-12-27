part of 'kaiju_pixels.dart';

extension _AtomicBreath on KaijuPixels {
  void _beam(double t) {
    if (t < .06 || t >= .77) return;
    if (t < .23) {
      _focus(portion(t, .06, .23));
      return;
    }

    // The leading edge races out. At cutoff the trailing edge follows it.
    // Neither edge ever travels back toward the mouth.
    final front = portion(t, .23, CityTimeline.hit);
    final back = portion(t, .68, .75);
    final drop = 5 + 11 * ease(t, .30, .65);
    final length = 26 + 2 * (ease(t, .22, .29) - ease(t, .29, .43));
    const slices = 52;
    for (int i = (back * slices).floor(); i < front * slices; i++) {
      final p = i / slices;
      final x = 6 - p * length;
      final y = 9.5 + drop * p;
      final wave = (p * 5 - t * 14) % 1;
      final r = 1.5 + p * (4.5 + wave * 1.7);
      // A hard silhouette, dithered edges, a white-hot axial ray and
      // staggered high-speed streaks in the direction of travel.
      _block(x, y - r, .75, 2 * r, ink);
      _block(x, y - r * .77, .75, 1.54 * r, silver);
      _block(x, y - r * .47, .75, .94 * r, paper);
      if (wave < .62) _block(x, y - r * .68, .75, .5, paper);
      if (wave > .45) _block(x, y + r * .56, .75, .5, paper);
      if (wave > .60 && i > 6) {
        _block(x, y - r - 1, .75, .5, ink);
      }
    }
    if (t >= CityTimeline.hit) _impact(6 - length, 9.5 + drop, t);
  }

  void _focus(double p) {
    for (var i = 0; i < 10; i++) {
      final radius = (1 - p) * (6 + i % 4);
      final x = 2 - radius * math.cos(i * .34 - 1.5);
      final y = 9 + radius * math.sin(i * .34 - 1.5);
      _block(x, y, 1, 1, ink);
      _block(x + .25, y + .25, .5, .5, paper);
    }
    final r = 3 * p;
    _block(2 - r, 9 - r, 2 * r, 2 * r, ink);
    _block(2 - r * .7, 9 - r * .7, r * 1.4, r * 1.4, paper);
    _block(1.75, 9 - r * 2, .5, r * 4, paper);
  }

  void _impact(double x, double y, double t) {
    final power = (1 - ease(t, .74, .77)) * (1 + .4 * (1 - ease(t, .30, .4)));
    for (var i = 0; i < 13; i++) {
      final a = i * math.pi * 2 / 13;
      final r = power * (6 + (i * 7 - t * 53) % 5);
      for (double j = 3; j < r; j += .8) {
        final w = 2.5 * (1 - j / r) + .5;
        final dx = x + j * math.cos(a);
        final dy = y + j * math.sin(a);
        _block(dx - w / 2, dy - w / 2, w, w, ink);
        if (j < r * .8) _block(dx - .5, dy - .5, 1, 1, paper);
      }
    }
    final r = 4 * power;
    _block(x - r, y - r * .6, 2 * r, 1.2 * r, paper);
    _block(x - r * .6, y - r, 1.2 * r, 2 * r, paper);
  }
}
