import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../sprite_engine/kaiju_definition.dart';
import '../sprite_engine/procedural_pixel_renderer.dart';

class KaijuGame extends FlameGame {
  KaijuDefinition _kaijuDef;
  String _currentAction;
  Color _backgroundColor;

  PositionComponent? _kaijuComponent;
  SpriteAnimationComponent? _spriteKaijuComponent;
  ProceduralKaijuComponent? _proceduralKaijuComponent;

  KaijuGame({
    required KaijuDefinition kaijuDef,
    String currentAction = 'idle',
    Color backgroundColor = const Color(0xFFC5BEAA),
  })  : _kaijuDef = kaijuDef,
        _currentAction = currentAction,
        _backgroundColor = backgroundColor,
        super(
          camera: CameraComponent.withFixedResolution(width: 256, height: 256),
        );

  @override
  Color backgroundColor() => _backgroundColor;

  @override
  Future<void> onLoad() async {
    camera.viewfinder.anchor = Anchor.topLeft;

    // 1. Add default containment room layer (procedural fallback if PNG missing)
    world.add(
      ProceduralScenarioLayerComponent(
        layerKey: 'default_room_wall',
        position: Vector2.zero(),
        size: Vector2(256, 256),
        priority: 0,
      ),
    );

    // 2. Load Kaiju sprite sheet or procedural pixel-art fallback
    await _buildKaijuComponent();
  }

  Future<void> _buildKaijuComponent() async {
    if (_kaijuComponent != null) {
      _kaijuComponent!.removeFromParent();
    }

    bool hasAsset = false;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final fullPath = 'assets/sprites/${_kaijuDef.spriteSheetAsset}';
      hasAsset = manifest.listAssets().contains(fullPath);
    } catch (_) {
      hasAsset = false;
    }

    if (hasAsset) {
      try {
        images.prefix = 'assets/sprites/';
        final spriteSheet = await images.load(_kaijuDef.spriteSheetAsset);
        final animData = _kaijuDef.getAnimationData(_currentAction);
        final animation = SpriteAnimation.fromFrameData(spriteSheet, animData);

        final spriteComp = SpriteAnimationComponent(
          animation: animation,
          size: Vector2(
            _kaijuDef.frameWidth.toDouble(),
            _kaijuDef.frameHeight.toDouble(),
          ),
          position: Vector2(128, 148),
          anchor: Anchor.center,
          priority: 50,
          paint: Paint()..filterQuality = FilterQuality.none,
        );
        _spriteKaijuComponent = spriteComp;
        _proceduralKaijuComponent = null;
        _kaijuComponent = spriteComp;
        world.add(spriteComp);
        return;
      } catch (_) {}
    }

    // Automatic fallback to procedural pixel-art Flame Canvas rendering
    final procComp = ProceduralKaijuComponent(
      kaijuType: _kaijuDef.kaijuType,
      actionState: _currentAction,
      position: Vector2(128, 148),
    );
    _proceduralKaijuComponent = procComp;
    _spriteKaijuComponent = null;
    _kaijuComponent = procComp;
    world.add(procComp);
  }

  void updateState({
    required KaijuDefinition kaijuDef,
    required String action,
    required Color backgroundColor,
  }) {
    _backgroundColor = backgroundColor;

    final typeChanged = kaijuDef.kaijuType != _kaijuDef.kaijuType;
    final actionChanged = action != _currentAction;
    _kaijuDef = kaijuDef;
    _currentAction = action;

    if (typeChanged) {
      _buildKaijuComponent();
      return;
    }

    if (actionChanged) {
      if (_proceduralKaijuComponent != null) {
        _proceduralKaijuComponent!.actionState = _currentAction;
      } else if (_spriteKaijuComponent != null) {
        images.load(_kaijuDef.spriteSheetAsset).then((sheet) {
          final animData = _kaijuDef.getAnimationData(_currentAction);
          _spriteKaijuComponent?.animation =
              SpriteAnimation.fromFrameData(sheet, animData);
        }).catchError((_) {});
      }
    }
  }
}
