import '../scene_art.dart';
import 'city_tones.dart';

const cityTowers = <(double, double, double)>[
  (0, 15, 62),
  (17, 22, 97),
  (42, 14, 54),
  (58, 13, 41),
  (175, 14, 49),
  (191, 22, 109),
  (216, 14, 64),
  (232, 24, 88),
];

double roofHeight(double h) => h + (h > 90 ? 24 : 5);

void drawTowers(SceneArt art) {
  art.canvas.translate(art.city.pan, 0);
  for (final (x, w, h) in cityTowers) {
    art.facade(x, roofHeight(h), () {
      final top = base - h;
      art.block(x, top, w, h, ink);
      art.block(x + 2, top + 2, w - 7, h - 2, art.shade);
      art.block(x + 3, top - 5, w - 6, 5, ink);
      if (h > 90) {
        art.block(x + 6, top - 10, w - 12, 5, art.shade);
        art.block(x + 10, top - 24, 2, 16, ink);
      }
      for (var y = top + 5; y < base - 4; y += 7) {
        for (var col = x + 3; col < x + w - 5; col += 5) {
          art.block(
            col,
            y,
            3,
            3,
            (col + y) % 4 < (art.light.isDay ? 1 : 2) ? ink : sky,
          );
        }
      }
    });
  }
}
