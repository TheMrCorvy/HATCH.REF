import 'dart:math' as math;
import 'dart:ui';
import '../../plugins/city/city_frame.dart';
import '../../plugins/main_room/main_room_layout.dart';
import 'sleep_motion.dart';

part 'kaiju_face.dart';
part 'kaiju_body.dart';
part 'kaiju_overhead.dart';
part 'kaiju_reactions.dart';
part 'atomic_breath.dart';

/// Shared 32-cell artwork for the live companion and the static catalog.
class KaijuPixels {
  KaijuPixels(
    this.canvas,
    String type, {
    this.ink = const Color(0xff000000),
    this.paper = const Color(0xffffffff),
    required this.scale,
    required this.silver,
  }) : robot = type == 'boltbud';

  final bool robot;
  final Canvas canvas;
  final Color ink, paper, scale, silver;
  Color get armor => robot ? silver : scale;
  final _paint = Paint()..isAntiAlias = false;
  double _unit = 4;

  void _block(double x, double y, double w, double h, Color color) {
    double grid(double v) => (v * _unit).roundToDouble();
    canvas.drawRect(
      Rect.fromLTWH(grid(x), grid(y), grid(w), grid(h)),
      _paint..color = color,
    );
  }

  void draw({
    double turn = 0,
    double age = 0,
    CityFrame city = const CityFrame(),
    String action = 'idle',
    SleepPose sleep = const SleepPose(),
    double distance = 0,
  }) {
    if (turn > .6) {
      overhead(
        action == 'closing_door' ? RoomWalk.up : RoomWalk.down,
        distance,
      );
      return;
    }

    canvas.save();
    if (city.returning) {
      canvas.translate(128, 0);
      canvas.scale(-1, 1);
    }
    _unit = 4 - turn;
    canvas.translate(16 * turn, 16 * turn);
    final curl = sleep.curl;
    final phase = distance > 0 ? distance * math.pi / 22 : sleep.phase;
    final stride = math.sin(phase);
    final sway = (1 + math.cos(age * 3.4)) * (1 - curl);
    final breath = math.sin(age * 2.2) * .42;
    final bob = sway / 4 + breath * curl - stride.abs() * .75;

    _block(6 - curl, 28, 20 + 2 * curl, 1.5, scale);
    if (curl < .5) _tail(sway, curl, turn, pivot: city.pivot);
    _legs(stride, curl);
    _body(curl, bob, city);
    _profile(
      city,
      bob,
      curl,
      turn,
      curl > .8 && action != 'waking' || age % 3.7 > 3.54,
    );

    if (curl >= .5) _tail(sway, curl, turn);
    if (curl == 1 && action == 'sleeping') _snooze(age);
    canvas.restore();
  }
}
