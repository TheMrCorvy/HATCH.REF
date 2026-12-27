import 'package:flame/components.dart';
import 'package:flutter/foundation.dart';

@immutable
class KaijuDefinition {
  final String itemId;
  final String kaijuType;
  final String displayName;
  final int priceCredits;
  final String traitsDescription;
  final String spriteSheetAsset;
  final int frameWidth;
  final int frameHeight;
  final Map<String, SpriteAnimationData> actions;

  const KaijuDefinition({
    required this.itemId,
    required this.kaijuType,
    required this.displayName,
    required this.priceCredits,
    required this.traitsDescription,
    required this.spriteSheetAsset,
    required this.frameWidth,
    required this.frameHeight,
    required this.actions,
  });

  SpriteAnimationData getAnimationData(String action) {
    return actions[action] ?? actions['idle']!;
  }
}

Map<String, SpriteAnimationData> _standardAnimations() {
  SpriteAnimationData row(int index, int frames, double secondsPerFrame) =>
      SpriteAnimationData.sequenced(
        amount: frames,
        stepTime: secondsPerFrame,
        textureSize: Vector2.all(128),
        texturePosition: Vector2(0, index * 128.0),
      );

  return Map.unmodifiable({
    'idle': row(0, 4, 0.25),
    'eating': row(1, 4, 0.20),
    'sleeping': row(2, 2, 0.60),
    'playing': row(3, 6, 0.12),
  });
}

final KaijuDefinition pipscaleDefinition = KaijuDefinition(
  itemId: 'item_pipscale',
  kaijuType: 'pipscale',
  displayName: 'Pipscale',
  priceCredits: 120,
  traitsDescription:
      'A giant reptile with jagged plates along its back and a powerful atomic breath.',
  spriteSheetAsset: 'kaijus/pipscale_spritesheet.png',
  frameWidth: 128,
  frameHeight: 128,
  actions: _standardAnimations(),
);

final KaijuDefinition boltbudDefinition = KaijuDefinition(
  itemId: 'item_boltbud',
  kaijuType: 'boltbud',
  displayName: 'Boltbud',
  priceCredits: 120,
  traitsDescription:
      'An armored kaiju with a reinforced steel body and a built-in laser.',
  spriteSheetAsset: 'kaijus/boltbud_spritesheet.png',
  frameWidth: 128,
  frameHeight: 128,
  actions: _standardAnimations(),
);

final List<KaijuDefinition> kaijuCatalog = [
  pipscaleDefinition,
  boltbudDefinition,
];

KaijuDefinition getKaijuDefinition(String kaijuType) {
  return kaijuCatalog.firstWhere(
    (d) => d.kaijuType == kaijuType,
    orElse: () => pipscaleDefinition,
  );
}
