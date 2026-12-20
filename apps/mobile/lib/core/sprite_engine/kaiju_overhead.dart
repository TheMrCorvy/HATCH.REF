part of 'procedural_pixel_renderer.dart';

extension _OverheadKaiju on ProceduralKaijuComponent {
  // Draw nose first for entry. The entire gait faces down on departure.
  void _overheadWalk(_Block block, Paint armor, bool cyber, double phase) {
    final stride = math.sin(phase);
    final bob = stride.abs() * 0.5;

    // The tip trails the hips by part of a step.
    for (int i = 0; i <= 12; i++) {
      final t = i / 12;
      final x = 16 + 4 * t * math.sin(phase / 2 - 2 * t);
      final r = 3.5 - 2.8 * t;
      block(x - r, 18.0 + i, r * 2, 1.5, _ink);
      block(x - r / 2, 18.0 + i, r * 0.7, 1, armor);
    }

    for (final side in [-1.0, 1.0]) {
      final step = side * stride;
      final foot = 14 + 2 * step;
      final x = 16 + side * 6;
      block(x - 2, foot, 4, 6, _ink);
      block(x - 1, foot + 1, 2, 3, armor);
      // Keep the small arms tucked against the chest throughout the stride.
      block(x - 2, 8, 4, 4, _ink);
      block(x - 2, 9, 1, 1, _light);
      block(x + 1, 9, 1, 1, _light);
    }
    block(11, 7, 10, 13, _ink);
    block(10, 10, 12, 8, _ink);
    block(12, 19, 8, 3, _ink);
    block(12, 9, 8, 10, armor);

    // Paired eyes, squared muzzle and a row of jagged dorsal plates.
    block(11, 4 + bob, 10, 5, _ink);
    block(12, 2 + bob, 8, 6, _ink);
    block(13, 1 + bob, 6, 2, _ink);
    block(13, 3 + bob, 6, 1, armor);
    for (final x in [12.0, 18.0]) {
      block(x, 5 + bob, 2, cyber ? 2 : 1, _light);
      block(x, 7 + bob, 2, 1, armor);
    }
    for (int i = 0; i < 5; i++) {
      final y = 8 + bob + 3 * i;
      final r = i == 4 ? 2.0 : 3.0;
      block(16 - r, y, 2 * r, 3, _ink);
      block(17 - r, y + 1, 2 * r - 2, 1, _silver);
      block(15, y, 2, 1, cyber ? _light : armor);
    }
  }
}
