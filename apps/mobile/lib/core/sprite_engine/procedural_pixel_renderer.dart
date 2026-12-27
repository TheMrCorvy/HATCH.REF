import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../plugins/main_room/main_room_layout.dart';
import '../../plugins/city/city_frame.dart';
import '../../plugins/models/sleep_config.dart';
import 'kaiju_pixels.dart';
import 'procedural_room.dart';
import 'room_lighting.dart';
import 'sleep_motion.dart';

export 'procedural_room.dart';

class ProceduralKaijuComponent extends PositionComponent {
  ProceduralKaijuComponent({
    required this.kaijuType,
    this.actionState = 'idle',
    Vector2? position,
    this.lighting = const RoomLighting.noon(),
    SleepConfig sleep = const SleepConfig(),
    Duration? remainingEntry,
  }) : motion = SleepMotion(sleep),
       super(
         position: position ?? roomAnchor(),
         size: Vector2.all(128),
         anchor: Anchor.center,
         priority: 50,
       ) {
    if (actionState == 'sleeping') motion.begin(remaining: remainingEntry);
    if (actionState == 'waking') {
      motion
        ..begin(remaining: remainingEntry ?? Duration.zero)
        ..wake();
    }
  }

  final SleepMotion motion;
  RoomWalk? roomWalk;
  double walkDistance = 0;
  double turn = 0;
  RoomLighting lighting;
  final String kaijuType;
  String actionState;
  // A full sleeper is already idle in the game state while it rises in place.
  String get poseAction =>
      actionState == 'idle' && motion.waking ? 'waking' : actionState;
  double _age = 0;
  CityFrame city = const CityFrame();

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    motion.advance(dt);
  }

  void startAction(String action) {
    if (action == 'sleeping') {
      motion.begin();
    } else {
      motion.wake();
    }
    city = const CityFrame();
    actionState = action;
  }

  @override
  void render(Canvas canvas) {
    final art = KaijuPixels(
      canvas,
      kaijuType,
      scale: lighting.tone(59, 80),
      silver: lighting.tone(125, 160),
    );
    if (roomWalk case final direction?) {
      art.overhead(direction, walkDistance);
      return;
    }
    art.draw(
      turn: turn,
      age: _age,
      city: city,
      action: poseAction,
      sleep: motion.pose,
      distance: walkDistance,
    );
  }
}
