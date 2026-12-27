part of 'kaiju_pixels.dart';

extension DoorwayPose on KaijuPixels {
  void overhead(RoomWalk direction, double distance) {
    canvas.save();
    if (direction == RoomWalk.down) {
      canvas.translate(128, 128);
      canvas.scale(-1, -1);
    }
    canvas.translate(16, 16);
    _unit = 3;
    _overheadWalk(distance * math.pi / 21);
    canvas.restore();
  }

  void _overheadWalk(double phase) {
    final stride = math.sin(phase);
    final bob = stride.abs() * 0.5;

    // The tip trails the hips by part of a step.
    for (int i = 0; i <= 12; i++) {
      final t = i / 12;
      final x = 16 + 4 * t * math.sin(phase / 2 - 2 * t);
      final r = 3.5 - 2.8 * t;
      _block(x - r, 18.0 + i, r * 2, 1.5, ink);
      _block(x - r / 2, 18.0 + i, r * 0.7, 1, armor);
    }

    for (final side in [-1.0, 1.0]) {
      final step = side * stride;
      final foot = 14 + 2 * step;
      final x = 16 + side * 6;
      _block(x - 2, foot, 4, 6, ink);
      _block(x - 1, foot + 1, 2, 3, armor);
      // Keep the small arms tucked against the chest throughout the stride.
      _block(x - 2, 8, 4, 4, ink);
      _block(x - 2, 9, 1, 1, paper);
      _block(x + 1, 9, 1, 1, paper);
    }
    _block(11, 7, 10, 13, ink);
    _block(10, 10, 12, 8, ink);
    _block(12, 19, 8, 3, ink);
    _block(12, 9, 8, 10, armor);

    // Paired eyes, squared muzzle and a row of jagged dorsal plates.
    _block(11, 4 + bob, 10, 5, ink);
    _block(12, 2 + bob, 8, 6, ink);
    _block(13, 1 + bob, 6, 2, ink);
    _block(13, 3 + bob, 6, 1, armor);
    for (final x in [12.0, 18.0]) {
      _block(x, 5 + bob, 2, robot ? 2 : 1, paper);
      _block(x, 7 + bob, 2, 1, armor);
    }
    for (int i = 0; i < 5; i++) {
      final y = 8 + bob + 3 * i;
      final r = i == 4 ? 2.0 : 3.0;
      _block(16 - r, y, 2 * r, 3, ink);
      _block(17 - r, y + 1, 2 * r - 2, 1, silver);
      _block(15, y, 2, 1, robot ? paper : armor);
    }
  }
}
