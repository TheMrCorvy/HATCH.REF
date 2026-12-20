import 'dart:ui';
import '../../core/sprite_engine/sleep_motion.dart';

enum RoomWalk { up, down }

typedef RoomFrame = ({double x, double y, double doorOpen, RoomWalk? walk});

/// Virtual pixels on the 256-square stage. The aisle runs beside the chair.
abstract final class MainRoomLayout {
  static const mattress = Rect.fromLTWH(98, 29, 134, 76);
  static const aisle = 168.0;
  static const standingY = 180.0;
  static const threshold = 248.0;
  static const outside = 256.0 + 64;
  static const opening = 64.0;
  static const hinge = Offset(238, 256);
  static double get doorwayX => hinge.dx - opening / 2;

  // Fractions of the configured exit and door phases spent opening and crossing.
  static const _openBy = 0.2;
  static const _clearBy = 0.6;

  // The curled pixels are centered 28px below the 128px frame's center.
  static double get sleepingY => mattress.center.dy - 28;

  static RoomFrame frame(String action, double progress, SleepPose pose) {
    var x = aisle;
    var y = standingY;
    var door = 0.0;
    RoomWalk? walk;
    switch (action) {
      case 'walking_out':
        door = (progress / _openBy).clamp(0, 1);
        walk = RoomWalk.down;
        if (progress >= _openBy) {
          final travel = (progress - _openBy) / (1 - _openBy);
          y = lerpDouble(standingY, outside, travel)!;
        }
      case 'fade_to_black':
        door = 1;
        y = outside;
        walk = RoomWalk.down;
      case 'fade_from_black':
        // Start opening during the fade. The head reaches the sill after
        // the door has finished its quarter turn.
        door = (progress / 0.55).clamp(0, 1);
        walk = RoomWalk.up;
        final approach = ((progress - 0.4) / 0.6).clamp(0.0, 1.0);
        y = lerpDouble(outside, threshold, approach)!;
      case 'closing_door':
        // Close behind the tail once it clears the sill.
        final crossing = (progress / _clearBy).clamp(0.0, 1.0);
        walk = RoomWalk.up;
        y = lerpDouble(threshold, standingY, crossing)!;
        door = ((1 - progress) / (1 - _clearBy)).clamp(0, 1);
      case 'sleeping':
      case 'waking':
        // Narrow the usual oval to the aisle, step onto the mattress, then
        // compensate for the body folding into the lower half of the frame.
        x += pose.x / 4 + (mattress.center.dx - aisle) * pose.curl;
        y +=
            pose.y +
            (mattress.bottom - standingY) * pose.approach +
            (sleepingY - mattress.bottom) * pose.curl;
    }
    if (walk != null) {
      // Step aside from the door's sweep. Stay centered while crossing.
      final t = ((y - standingY) / 32).clamp(0.0, 1.0);
      x = lerpDouble(aisle, doorwayX, t * t * (3 - 2 * t))!;
    }
    return (
      x: x.roundToDouble(),
      y: y.roundToDouble(),
      doorOpen: door,
      walk: walk,
    );
  }
}
