import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'procedural_room.dart';
import 'room_lighting.dart';
import 'sleep_motion.dart';
import '../../plugins/main_room/main_room_layout.dart';
import '../../plugins/models/sleep_config.dart';

export 'procedural_room.dart';
part 'kaiju_pixels.dart';
part 'kaiju_overhead.dart';

typedef _Block = void Function(double, double, double, double, Paint);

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
  }

  final SleepMotion motion;
  RoomWalk? roomWalk;
  RoomLighting lighting;

  final String kaijuType;
  String actionState;
  double _elapsed = 0;

  // Grayscale source values for the two-tone shader.
  final _ink =
      Paint()
        ..color = const Color(0xFF000000)
        ..isAntiAlias = false;
  final _scale =
      Paint()
        ..color = const Color(0xFF505050)
        ..isAntiAlias = false;
  final _silver =
      Paint()
        ..color = const Color(0xFFA0A0A0)
        ..isAntiAlias = false;
  final _light =
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..isAntiAlias = false;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    motion.advance(dt);
  }

  void startAction(String action) {
    if (action == 'sleeping') {
      motion.begin();
    } else {
      motion.wake();
    }
    // Entry crosses two presentation phases in one continuous stride.
    if (actionState != 'fade_from_black' || action != 'closing_door') {
      _elapsed = 0;
    }
    actionState = action;
  }

  @override
  void render(Canvas canvas) {
    final pose = motion.pose;
    final curl = pose.curl;
    final frame = (_elapsed * 6).floor();
    final cyber = kaijuType == 'cyber_godzilla';
    _scale.color = lighting.tone(59, 80);
    _silver.color = lighting.tone(125, 160);
    final armor = cyber ? _silver : _scale;
    final fin = actionState == 'playing' && frame.isEven ? _light : armor;
    final walking = actionState == 'walking_out';
    final walkPhase = _elapsed * 13;
    final stride = walking ? math.sin(walkPhase) * 2.4 : pose.stride;
    final sway =
        walking
            ? (math.sin(walkPhase).abs() * 2).roundToDouble()
            : (frame ~/ 2 % 4 - 2).abs().toDouble();
    final breath = math.sin(_elapsed * 2.5) * 0.42;
    final bob =
        motion.resting
            ? breath
            : walking
            ? -math.sin(walkPhase * 2).abs() * 0.8
            : sway / 4 - pose.stride.abs() * 0.6;

    canvas.save();
    if (pose.right) {
      canvas.translate(128, 0);
      canvas.scale(-1, 1);
    }
    // Three pixels per block leave clearance for the swinging door.
    final unit = roomWalk == null ? 4.0 : 3.0;
    void block(double x, double y, double w, double h, Paint paint) {
      canvas.drawRect(
        Rect.fromLTWH(
          (x * unit).roundToDouble(),
          (y * unit).roundToDouble(),
          (w * unit).roundToDouble(),
          (h * unit).roundToDouble(),
        ),
        paint,
      );
    }

    if (roomWalk case final direction?) {
      if (direction == RoomWalk.down) {
        canvas.translate(128, 128);
        canvas.scale(-1, -1);
      }
      canvas.translate(16, 16);
      _overheadWalk(block, armor, cyber, walkPhase);
      canvas.restore();
      return;
    }
    block(6 - curl, 28, 20 + 2 * curl, 1.5, _scale);
    if (curl < 0.5) _tail(block, armor, sway, curl);
    _legs(block, armor, stride, curl);

    // Fold the spine over the hips. Feet remain on the street.
    for (var i = 0; i < 4; i++) {
      final x = 15 + i * 2.0 + (i * 2 - 5) * curl;
      final y = 5 + i * 4.5 + (13 - i * 4) * curl + bob;
      block(x, y, 3, 4, _ink);
      block(x + 2, y - 1, 2, 4, _ink);
      block(x + 4, y - 2, 1, 3, _ink);
      block(x + 2, y, 1, 2, fin);
      block(x + 3, y - 1, 1, 2, fin);
    }
    final shoulder = 10 + 9 * curl + bob;
    block(10, 6 + 15 * curl + bob, 7, 9 - 5 * curl, _ink);
    block(11, shoulder, 8 + 5 * curl, 14 - 6 * curl, _ink);
    block(
      10 - curl,
      shoulder + 4 - 2 * curl,
      12 + 4 * curl,
      9 - 4 * curl,
      _ink,
    );
    block(11, shoulder + 1, 3, 11 - 6 * curl, _silver);
    block(14, shoulder + 1, 3 + 5 * curl, 10 - 5 * curl, armor);
    for (double y = shoulder + 2; y < 22 + 2 * curl; y += 3) {
      block(11, y, cyber ? 6 : 2, 0.5, _ink);
      block(18, y + 1, 1, 1, armor);
    }
    final paw = 13 + 12 * curl + bob;
    block(8, paw, 8, 3, _ink);
    block(6, paw + 1, 4, 2, _ink);
    block(6, paw + 2, 1, 2, _ink);
    block(8, paw + 2, 1, 2, _ink);
    block(10, paw + 1, 5, 1, armor);

    canvas.save();
    canvas.translate(4 * curl, (17 * curl + bob) * 4);
    _head(block, cyber, armor, curl > 0.8 && !motion.waking);
    if (!motion.waking) _effect(block, frame);
    canvas.restore();
    if (curl >= 0.5) _tail(block, armor, sway, curl);
    if (motion.resting) {
      final puff = (frame ~/ 2 % 5).toDouble();
      block(4 - puff, 22 - puff, 2, 1, _silver);
      block(6 - puff, 20 - puff, 1, 1, _scale);
    }
    canvas.restore();
  }
}
