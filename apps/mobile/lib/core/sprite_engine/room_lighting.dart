import 'dart:math' as math;
import 'dart:ui';

class RoomLighting {
  static const horizonY = 121.0;

  final bool isDay;
  final double progress;
  final double daylight;

  const RoomLighting.noon() : isDay = true, progress = 0.5, daylight = 1;

  RoomLighting._(this.isDay, this.progress)
    : daylight = (0.45 + (isDay ? 0.55 : -0.55) * math.sin(math.pi * progress))
          .clamp(0.0, 1.0);

  factory RoomLighting.at(int minute, {int sunrise = 360, int sunset = 1080}) {
    const day = Duration.minutesPerDay;
    if (sunrise < 0 || sunset >= day || sunrise >= sunset) {
      sunrise = 360;
      sunset = 1080;
    }
    final length = sunset - sunrise;
    final elapsed = (minute - sunrise) % day;
    return elapsed < length
        ? RoomLighting._(true, elapsed / length)
        : RoomLighting._(false, (elapsed - length) / (day - length));
  }

  double get x => (20 + progress * 216).roundToDouble();
  double get y =>
      (horizonY - math.sin(progress * math.pi) * 68).roundToDouble();
  double get bias => -0.08 * (1 - daylight);

  Color get sky => tone(68, 255);

  Color tone(int night, int noon) {
    final value = (night + (noon - night) * daylight).round();
    return Color.fromARGB(255, value, value, value);
  }
}
