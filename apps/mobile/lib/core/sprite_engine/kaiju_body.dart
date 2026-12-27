part of 'kaiju_pixels.dart';

extension _Body on KaijuPixels {
  void _body(double curl, double bob, CityFrame city) {
    // Fold the spine over the hips. Feet remain on the street.
    final glow = city.charge;
    for (var i = 0; i < 4; i++) {
      final fin = glow > .83 - i * .24 ? paper : armor;
      final x = 15 + i * 2.0 + (i * 2 - 5) * curl;
      final y = 5 + i * 4.5 + (13 - i * 4) * curl + bob;
      _block(x, y, 3, 4, ink);
      _block(x + 2, y - 1, 2, 4, ink);
      _block(x + 4, y - 2, 1, 3, ink);
      _block(x + 2, y, 1, 2, fin);
      _block(x + 3, y - 1, 1, 2, fin);
    }
    final shoulder = 10 + 9 * curl + bob;
    _block(10, 6 + 15 * curl + bob, 7, 9 - 5 * curl, ink);
    _block(11, shoulder, 8 + 5 * curl, 14 - 6 * curl, ink);
    _block(
      10 - curl,
      shoulder + 4 - 2 * curl,
      12 + 4 * curl,
      9 - 4 * curl,
      ink,
    );
    _block(11, shoulder + 1, 3, 11 - 6 * curl, silver);
    _block(14, shoulder + 1, 3 + 5 * curl, 10 - 5 * curl, armor);
    for (double y = shoulder + 2; y < 22 + 2 * curl; y += 3) {
      _block(11, y, robot ? 6 : 2, 0.5, ink);
      _block(18, y + 1, 1, 1, armor);
    }
    final reach = ease(city.eat, .27, .34) - ease(city.eat, .48, .59);
    final paw = 13 + 12 * curl + bob - reach * city.lift * 3;
    final claw = 6 - 4 * reach;
    _block(claw + 2, paw, 14 - claw, 3, ink);
    _block(claw, paw + 1, 4, 2, ink);
    _block(claw, paw + 2, 1, 2, ink);
    _block(claw + 2, paw + 2, 1, 2, ink);
    _block(claw + 4, paw + 1, 11 - claw, 1, armor);
  }

  void _tail(double sway, double curl, double turn, {double pivot = 0}) {
    // A tapered tail swings behind the hips, then wraps across the paws.
    // Draw the continuous highlight over the silhouette, including the tip.
    for (final rim in [false, true]) {
      for (var i = 0; i <= 24; i++) {
        final t = i / 24;
        final x = 21 + 9 * math.sin(t * 1.6) - curl * 23 * t * t;
        final y =
            22 +
            2 * math.sin(t * math.pi) -
            (6 + sway) * t * t +
            curl * (2 + (10 + sway) * t * t);
        final radius = 3 - 2.1 * t;
        final dx = (16 - x) * (turn + pivot);
        final dy = (12 - 10 * t - y) * turn;
        if (rim) {
          _block(
            x + dx - radius / 2,
            y + dy - radius * 0.65,
            radius,
            0.7,
            curl > 0.6 ? silver : armor,
          );
        } else {
          _block(x + dx - radius, y + dy - radius, radius * 2, radius * 2, ink);
        }
      }
    }
  }

  void _legs(double stride, double curl) {
    for (final side in [-1, 1]) {
      final step = stride * side;
      final x = (side < 0 ? 10 : 17) + 1.6 * step + side * curl;
      final lift = math.max(0.0, step) * 1.6;
      _block(x, 21 + curl * 2, 5, 7 - curl * 2 - lift, ink);
      _block(x + 1, 22 + curl * 2, 3, 3 - curl, armor);
      _block(x - 2, 27 - lift, 7, 2, ink);
      _block(x - 2, 28 - lift, 1, 1, paper);
      _block(x, 28 - lift, 1, 1, paper);
    }
  }
}
