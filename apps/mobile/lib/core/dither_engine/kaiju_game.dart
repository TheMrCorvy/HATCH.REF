import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../sprite_engine/room_lighting.dart';
import '../../plugins/models/sleep_config.dart';
import '../sprite_engine/sprite_sheet_loader.dart';
import '../sprite_engine/kaiju_definition.dart';
import '../sprite_engine/procedural_pixel_renderer.dart';

class KaijuGame extends FlameGame {
  KaijuDefinition _kaijuDef;
  String _currentAction;
  int _actionRevision;
  final SleepConfig sleep;
  Duration? _remainingEntry;
  double _doorCloseElapsed = 0;
  int _doorCloseDurationMs = 500;
  int _walkOutDurationMs = 2200;
  late final ProceduralScenarioLayerComponent _room;

  PositionComponent? _kaijuComponent;
  final _loader = SpriteSheetLoader();
  ui.Image? _sheet;

  KaijuGame({
    required KaijuDefinition kaijuDef,
    String scenarioKey = 'main_room',
    this.sleep = const SleepConfig(),
    String currentAction = 'idle',
    int actionRevision = 0,
  }) : _kaijuDef = kaijuDef,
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
    if (_currentAction == 'walking_out' && _kaijuComponent != null) {
      final seconds = (_walkOutDurationMs / 1000).clamp(0.1, 30.0);
      _kaijuComponent!.position.x -= 208 / seconds * dt;
    }
    if (_currentAction == 'closing_door') {
      _doorCloseElapsed += dt;
      _room.doorOpen = (1 - _doorCloseElapsed / (_doorCloseDurationMs / 1000))
          .clamp(0, 1);
    }
  }

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;

    world.add(_room);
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
              position: roomAnchor(),
              anchor: Anchor.center,
              priority: 50,
              paint: Paint()..filterQuality = FilterQuality.none,
            );
    _kaijuComponent = component;
    world.add(component);
  }

  SpriteAnimation _animation(ui.Image sheet) => SpriteAnimation.fromFrameData(
    sheet,
    _kaijuDef.getAnimationData(_currentAction),
  );

  void updateState({
    required KaijuDefinition kaijuDef,
    required String action,
    required String scenarioKey,
    required int actionRevision,
    required RoomLighting lighting,
    required int doorCloseDurationMs,
    required int transitionDurationMs,
    Duration? remainingEntry,
  }) {
    _room.lighting = lighting;
    _doorCloseDurationMs = doorCloseDurationMs;
    if (action == 'walking_out') {
      _walkOutDurationMs =
          transitionDurationMs > 0 ? transitionDurationMs : 2200;
    }
    _room.layerKey = scenarioKey;
    if (action == 'walking_out') {
      _room.doorOpen = scenarioKey == 'main_room' ? 1 : 0;
    } else if (action == 'closing_door') {
      _doorCloseElapsed = 0;
      _room.doorOpen = 1;
    } else if (action == 'fade_from_black' && scenarioKey == 'main_room') {
      _room.doorOpen = 1;
    } else if (scenarioKey != 'main_room') {
      _room.doorOpen = 0;
    }
    _remainingEntry = remainingEntry;
    final current = _kaijuComponent;
    if (current is ProceduralKaijuComponent) current.lighting = lighting;

    final typeChanged = kaijuDef.kaijuType != _kaijuDef.kaijuType;
    final actionChanged = action != _currentAction;
    final actionRestarted = actionRevision != _actionRevision;
    _kaijuDef = kaijuDef;
    _currentAction = action;
    _actionRevision = actionRevision;

    if (typeChanged) {
      _kaijuComponent?.removeFromParent();
      _kaijuComponent = null;
      _sheet = null;
      _selectKaiju();
    } else if (actionChanged || actionRestarted) {
      final component = _kaijuComponent;
      final sheet = _sheet;
      if (component is ProceduralKaijuComponent) {
        component.startAction(action);
      } else if (component is SpriteAnimationComponent && sheet != null) {
        component.animation = _animation(sheet);
      }
      if (!{
        'walking_out',
        'closing_door',
        'fade_to_black',
        'fade_from_black',
      }.contains(action)) {
        component?.position.setFrom(roomAnchor());
      }
    }
    if (!typeChanged && current is ProceduralKaijuComponent) {
      current.motion.catchUp(remainingEntry);
    }
  }
}
