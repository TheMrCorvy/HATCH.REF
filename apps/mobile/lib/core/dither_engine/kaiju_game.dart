import 'dart:async';
import 'dart:math' show max;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../../plugins/scene_element.dart';
import '../../plugins/city/city_frame.dart';
import '../../plugins/main_room/main_room_layout.dart';
import '../../plugins/models/sleep_config.dart';
import '../sprite_engine/kaiju_definition.dart';
import '../sprite_engine/procedural_pixel_renderer.dart';
import '../sprite_engine/room_lighting.dart';
import '../sprite_engine/sleep_motion.dart';
import '../sprite_engine/sprite_sheet_loader.dart';

class KaijuGame extends FlameGame {
  KaijuDefinition _kaijuDef;
  String _currentAction;
  int _actionRevision;
  final SleepConfig sleep;
  Duration? _remainingEntry;
  double _elapsed = 0;
  int _durationMs = 2200;
  late final ProceduralScenarioLayerComponent _room;
  final _street = roomAnchor();
  final CityTimeline _city;

  PositionComponent? _kaijuComponent;
  final _loader = SpriteSheetLoader();
  ui.Image? _sheet;

  KaijuGame({
    required KaijuDefinition kaijuDef,
    String scenarioKey = 'main_room',
    CityTimeline? city,
    this.sleep = const SleepConfig(),
    String currentAction = 'idle',
    int actionRevision = 0,
  }) : _kaijuDef = kaijuDef,
       _city = city ?? CityTimeline(defaultRebuildMs),
       _currentAction = currentAction,
       _actionRevision = actionRevision,
       super(
         camera: CameraComponent.withFixedResolution(width: 256, height: 256),
       ) {
    _room = ProceduralScenarioLayerComponent(
      layerKey: scenarioKey,
      position: Vector2.zero(),
      size: Vector2(256, 256),
      priority: 0,
    );
  }

  @override
  Color backgroundColor() => _room.lighting.sky;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    _placeKaiju();
  }

  void _placeKaiju() {
    final component = _kaijuComponent;
    if (component == null) return;
    final progress = (_elapsed * 1000 / _durationMs).clamp(0.0, 1.0);
    final specimen = component is ProceduralKaijuComponent ? component : null;
    if (_room.layerKey == 'city') {
      final frame = _city.sample(_currentAction, _actionRevision, progress);
      _room.city = frame;
      specimen?.city = frame;
      final step = switch (_currentAction) {
        'walking_out' => -208 * progress * progress * (3 - 2 * progress),
        'fade_to_black' => -208.0,
        'fade_from_black' => 60 * (1 - progress) * (1 - progress),
        _ => frame.offset,
      };
      _room.doorOpen = 0;
      specimen?.roomWalk = null;
      specimen?.turn = 0;
      specimen?.walkDistance =
          frame.eat > 0 || frame.play > 0 ? frame.distance : step.abs();
      component.position.setValues(_street.x + step.round(), _street.y);
      return;
    }

    specimen?.city = const CityFrame();
    if (_currentAction == 'waking') specimen?.motion.catchUpWake(_elapsed);
    final pose =
        specimen?.motion.pose ??
        (_currentAction == 'sleeping'
            ? const SleepPose(approach: 1, curl: 1)
            : const SleepPose());
    final frame = MainRoomLayout.frame(
      specimen?.poseAction ?? _currentAction,
      progress,
      pose,
    );
    _room.doorOpen = frame.doorOpen;
    specimen?.roomWalk = frame.walk;
    specimen?.turn = frame.doorOpen * frame.doorOpen * (3 - 2 * frame.doorOpen);
    specimen?.walkDistance =
        frame.walk == null ? 0 : (frame.y - MainRoomLayout.standingY).abs();
    component.position.setValues(frame.x, frame.y);
  }

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;

    await world.add(_room);
    await _selectKaiju();
  }

  Future<void> _selectKaiju() =>
      _loader.select(_kaijuDef.spriteSheetAsset, _replaceKaiju);

  void _replaceKaiju(ui.Image? sheet) {
    _kaijuComponent?.removeFromParent();
    _sheet = sheet;
    final PositionComponent component =
        sheet == null
            ? ProceduralKaijuComponent(
              kaijuType: _kaijuDef.kaijuType,
              actionState: _currentAction,
              lighting: _room.lighting,
              sleep: sleep,
              remainingEntry: _remainingEntry,
            )
            : SpriteAnimationComponent(
              animation: _animation(sheet),
              size: Vector2(
                _kaijuDef.frameWidth.toDouble(),
                _kaijuDef.frameHeight.toDouble(),
              ),
              anchor: Anchor.center,
              priority: 50,
              paint: Paint()..filterQuality = FilterQuality.none,
            );
    _kaijuComponent = component;
    _placeKaiju();
    unawaited(Future<void>.value(world.add(component)));
  }

  SpriteAnimation _animation(ui.Image sheet) => SpriteAnimation.fromFrameData(
    sheet,
    _kaijuDef.getAnimationData(_currentAction),
  );

  void updateState({
    required KaijuDefinition kaijuDef,
    required String action,
    required String scenarioKey,
    List<SceneElement>? elements,
    required int actionRevision,
    required RoomLighting lighting,
    required int doorCloseDurationMs,
    required int transitionDurationMs,
    Duration? remainingEntry,
    Duration elapsedTravel = Duration.zero,
  }) {
    _room.lighting = lighting;
    final duration =
        action == 'closing_door' ? doorCloseDurationMs : transitionDurationMs;
    _durationMs = duration > 0 ? duration : 1;
    final sceneChanged = _room.layerKey != scenarioKey;
    _room.layerKey = scenarioKey;
    _room.elements = elements;
    _remainingEntry = remainingEntry;

    final typeChanged = kaijuDef.kaijuType != _kaijuDef.kaijuType;
    final restart =
        action != _currentAction || actionRevision != _actionRevision;
    if (sceneChanged || typeChanged || restart) {
      _elapsed = 0;
    }
    _elapsed = max(
      _elapsed,
      elapsedTravel.inMicroseconds / Duration.microsecondsPerSecond,
    );
    _kaijuDef = kaijuDef;
    _currentAction = action;
    _actionRevision = actionRevision;

    if (typeChanged) {
      _kaijuComponent?.removeFromParent();
      _kaijuComponent = null;
      _sheet = null;
      unawaited(_selectKaiju());
      return;
    }
    final current = _kaijuComponent;
    final sheet = _sheet;
    if (current is ProceduralKaijuComponent) {
      current.lighting = lighting;
      if (restart) current.startAction(action);
      current.motion.catchUp(remainingEntry);
    } else if (restart &&
        current is SpriteAnimationComponent &&
        sheet != null) {
      current.animation = _animation(sheet);
    }
    _placeKaiju();
  }
}
