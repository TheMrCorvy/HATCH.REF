part of 'kaiju_pixels.dart';

extension _Face on KaijuPixels {
  void _profile(
    CityFrame city,
    double bob,
    double curl,
    double turn,
    bool shut,
  ) {
    canvas.save();
    final nod = city.bite * 1.5 - city.charge + city.recoil + city.pivot;
    canvas.translate(
      ((curl + city.recoil + 5 * city.pivot + 5.5 * turn) * _unit)
          .roundToDouble(),
      ((17 * curl + bob + nod + 5 * turn) * _unit).roundToDouble(),
    );
    _head(shut || city.bite > .72, city.jaw * 2.5);
    if (city.play > 0) _beam(city.play);
    if (city.eat > .52 && city.eat < .64) _sparks(city.eat);
    canvas.restore();
  }

  void _head(bool closed, double gap) {
    // Stepped snout, brow, eye, nostril and teeth.
    _block(7, 3, 7, 7, ink);
    _block(9, 2, 4, 1, ink);
    _block(4, 5, 6, 5 + gap, ink);
    _block(3, 6, 2, 2, ink);
    _block(6, 10 + gap, 6, 1, ink);
    _block(9, 3, 4, 1, armor);
    if (closed) {
      _block(8, 5.5, 3, 0.5, paper);
    } else {
      _block(8, 5, robot ? 4 : 2, 1, paper);
      _block(9, 4.5, 2, 0.5, paper);
    }
    _block(5, 6, 0.75, 0.75, paper);
    _block(4, 8, 6, 0.5 + gap, paper);
    final tooth = gap > 1 ? ink : paper;
    _block(5, 8, 1, 1, tooth);
    _block(8, 8, 1, 1, tooth);
    if (robot) {
      _block(10, 1, 4, 2, silver);
      _block(12, 6, 2, 3, silver);
    }
  }
}
