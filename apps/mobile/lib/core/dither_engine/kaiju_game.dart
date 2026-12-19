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
  final _room = ProceduralScenarioLayerComponent(
    layerKey: 'default_room_wall',
    position: Vector2.zero(),
    size: Vector2(256, 256),
    priority: 0,
  );

  PositionComponent? _kaijuComponent;
  final _loader = SpriteSheetLoader();
  ui.Image? _sheet;

  KaijuGame({
    required KaijuDefinition kaijuDef,
    this.sleep = const SleepConfig(),
    String currentAction = 'idle',
    int actionRevision = 0,
  }) : _kaijuDef = kaijuDef,
       _currentAction = currentAction,
       _actionRevision = actionRevision,
       super(
         camera: CameraComponent.withFixedResolution(width: 256, height: 256),
       );

  @override
  Color backgroundColor() => _room.lighting.sky;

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
    required int actionRevision,
    required RoomLighting lighting,
    Duration? remainingEntry,
  }) {
    _room.lighting = lighting;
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
    }
    if (!typeChanged && current is ProceduralKaijuComponent) {
      current.motion.catchUp(remainingEntry);
    }
  }
}
