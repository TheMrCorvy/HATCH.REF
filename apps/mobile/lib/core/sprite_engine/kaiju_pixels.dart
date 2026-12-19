part of 'procedural_pixel_renderer.dart';

extension _KaijuPixels on ProceduralKaijuComponent {
  void _head(_Block block, bool cyber, Paint armor, bool closed) {
    // Stepped snout, brow, eye, nostril and teeth.
    block(7, 3, 7, 7, _ink);
    block(9, 2, 4, 1, _ink);
    block(4, 5, 6, 5, _ink);
    block(3, 6, 2, 2, _ink);
    block(6, 10, 6, 1, _ink);
    block(9, 3, 4, 1, armor);
    if (closed) {
      block(8, 5.5, 3, 0.5, _light);
    } else {
      block(8, 5, cyber ? 4 : 2, 1, _light);
      block(9, 4.5, 2, 0.5, _light);
    }
    block(5, 6, 0.75, 0.75, _light);
    block(4, 8, 6, 0.5, _light);
    block(5, 8, 1, 1, _light);
    block(8, 8, 1, 1, _light);
    if (cyber) {
      block(10, 1, 4, 2, _silver);
      block(12, 6, 2, 3, _silver);
    }
  }

  void _effect(_Block block, int frame) {
    if (actionState == 'eating') {
      final chomp = frame.isEven ? 0.0 : 1.0;
      block(1 + chomp, 9, 4, 4, _ink);
      block(2 + chomp, 10, 2, 2, _silver);
      block(2, 14 + chomp, 1, 1, _ink);
      block(4, 15, 1, 1, _scale);
    } else if (actionState == 'playing') {
      for (int i = 0; i < 16; i++) {
        final y = 8 + i * 0.75 + math.sin(_elapsed * 18 + i) * 0.4;
        final spread = 0.5 + i * 0.24;
        block(4.0 - i, y - spread, 1, spread * 2, _ink);
        block(4.0 - i, y - spread / 2, 1, spread, i.isEven ? _light : _silver);
      }
    }
  }

  void _tail(_Block block, Paint armor, double sway, double curl) {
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
        if (rim) {
          block(
            x - radius / 2,
            y - radius * 0.65,
            radius,
            0.7,
            curl > 0.6 ? _silver : armor,
          );
        } else {
          block(x - radius, y - radius, radius * 2, radius * 2, _ink);
        }
      }
    }
  }

  void _legs(_Block block, Paint armor, double stride, double curl) {
    for (final side in [-1, 1]) {
      final step = stride * side;
      final x = (side < 0 ? 10 : 17) + 1.6 * step + side * curl;
      final lift = math.max(0.0, step) * 1.6;
      block(x, 21 + curl * 2, 5, 7 - curl * 2 - lift, _ink);
      block(x + 1, 22 + curl * 2, 3, 3 - curl, armor);
      block(x - 2, 27 - lift, 7, 2, _ink);
      block(x - 2, 28 - lift, 1, 1, _light);
      block(x, 28 - lift, 1, 1, _light);
    }
  }
}
