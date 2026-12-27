import 'dart:ui';
import '../scene_art.dart';

const base = 224.0;
const ink = Color(0xff151515);
const sky = Color(0xffcecece);
const bright = Color(0xffffffff);

extension CityTones on SceneArt {
  Color get shade => light.tone(84, 120);
  Color get mist => light.tone(115, 206);

  // Sink a whole facade below the curb on impact. Rebuild floor by floor.
  void facade(double x, double height, void Function() draw) {
    final damage = city.damage;
    if (damage == null) return draw();
    final fraction = damage.intact(x);
    if (fraction == 1) return draw();
    if (fraction == 0) return;
    canvas.save();
    final top = base - (height * fraction).round();
    canvas.clipRect(Rect.fromLTRB(-1, top, 260, base), doAntiAlias: false);
    if (damage.repair == 0) {
      canvas.translate(
        0,
        (height * (damage.beforeHit(x) - fraction)).roundToDouble(),
      );
    }
    draw();
    canvas.restore();
  }
}
