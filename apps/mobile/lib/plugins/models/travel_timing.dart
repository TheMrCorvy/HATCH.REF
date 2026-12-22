import 'dart:math';
import 'manifest_fields.dart';

final class TravelTiming {
  final Duration exit;
  final Duration fade;
  final Duration door;
  TravelTiming.fromParameters(Map<String, Object?> fields)
    : exit = Duration(
        milliseconds: max(
          2000,
          fields.integer('scenario_transition_ms', fallback: 2200),
        ),
      ),
      fade = Duration(
        milliseconds: max(1, fields.integer('scene_fade_ms', fallback: 800)),
      ),
      door = _doorDuration(fields.integer('door_close_ms'));
  static Duration _doorDuration(int ms) =>
      Duration(milliseconds: ms > 0 ? ms : 1200);
}
