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

final KaijuDefinition godzillaDefinition = KaijuDefinition(
  itemId: 'item_godzilla',
  kaijuType: 'godzilla',
  displayName: 'GODZILLA',
  priceCredits: 120,
  traitsDescription:
      'APEX SAURIAN TITAN. DORSAL PLATES, ATOMIC BREATH DISCHARGE, BALANCED METABOLIC STATS.',
  spriteSheetAsset: 'kaijus/godzilla_spritesheet.png',
  frameWidth: 128,
  frameHeight: 128,
  actions: {
    'idle': SpriteAnimationData.sequenced(
      amount: 4,
      stepTime: 0.25,
      textureSize: Vector2(128, 128),
      texturePosition: Vector2(0, 0),
    ),
    'eating': SpriteAnimationData.sequenced(
      amount: 4,
      stepTime: 0.20,
      textureSize: Vector2(128, 128),
      texturePosition: Vector2(0, 128),
    ),
    'sleeping': SpriteAnimationData.sequenced(
      amount: 2,
      stepTime: 0.60,
      textureSize: Vector2(128, 128),
      texturePosition: Vector2(0, 256),
    ),
    'playing': SpriteAnimationData.sequenced(
      amount: 6,
      stepTime: 0.12,
      textureSize: Vector2(128, 128),
      texturePosition: Vector2(0, 384),
    ),
  },
);

final KaijuDefinition cyberGodzillaDefinition = KaijuDefinition(
  itemId: 'item_cyber_godzilla',
  kaijuType: 'cyber_godzilla',
  displayName: 'CYBER_GODZILLA',
  priceCredits: 120,
  traitsDescription:
      'CYBERNETIC APEX TITAN CONSTRUCT. REINFORCED STEEL HULL, LASER DISCHARGE, HIGH OUTPUT.',
  spriteSheetAsset: 'kaijus/cyber_godzilla_spritesheet.png',
  frameWidth: 128,
  frameHeight: 128,
  actions: {
    'idle': SpriteAnimationData.sequenced(
      amount: 4,
      stepTime: 0.25,
      textureSize: Vector2(128, 128),
      texturePosition: Vector2(0, 0),
    ),
    'eating': SpriteAnimationData.sequenced(
      amount: 4,
      stepTime: 0.20,
      textureSize: Vector2(128, 128),
      texturePosition: Vector2(0, 128),
    ),
    'sleeping': SpriteAnimationData.sequenced(
      amount: 2,
      stepTime: 0.60,
      textureSize: Vector2(128, 128),
      texturePosition: Vector2(0, 256),
    ),
    'playing': SpriteAnimationData.sequenced(
      amount: 6,
      stepTime: 0.12,
      textureSize: Vector2(128, 128),
      texturePosition: Vector2(0, 384),
    ),
  },
);

final List<KaijuDefinition> kaijuCatalog = [
  godzillaDefinition,
  cyberGodzillaDefinition,
];

KaijuDefinition getKaijuDefinition(String kaijuType) {
  return kaijuCatalog.firstWhere(
    (d) => d.kaijuType == kaijuType,
    orElse: () => godzillaDefinition,
  );
}
