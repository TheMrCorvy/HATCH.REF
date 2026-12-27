part of 'kaiju_pixels.dart';

extension _Reactions on KaijuPixels {
  void _sparks(double t) {
    final p = portion(t, .52, .64);
    for (var i = 0; i < 6; i++) {
      final x = 4 - (3 + i * 7 % 5) * p;
      final y = 9 + (i - 3) * p * 2 + p * p * 3;
      final r = 1 - p * .75;
      _block(x - r, y, 2 * r, .5, ink);
      _block(x - .25, y - r, .5, 2 * r, ink);
      _block(x - .25, y, .5, .5, paper);
    }
  }

  void _snooze(double age) {
    final t = age % 2 / 2;
    final x = 2 + t * 2;
    final y = 17 - t * 3;
    _block(x, y, 3, .75, ink);
    _block(x + 1, y + .75, 1, .75, ink);
    _block(x, y + 1.5, 3, .75, ink);
  }
}
