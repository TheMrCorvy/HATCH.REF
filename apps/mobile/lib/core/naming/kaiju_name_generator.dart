import 'dart:math';

/// Full curated JoJo-inspired name pools per `Documentation/NameGeneration/02-per-type-name-pools.md`.
const Map<String, List<String>> pocCommonNamePools = {
  'godzilla': [
    'CRAZY_DIAMOND',
    'SILVER_CHARIOT',
    'HARVEST_NODE',
    'HARVEST_CALL',
    'HARVEST_SIGNAL',
    'SOFT_MACHINE',
  ],
  'cyber_godzilla': [
    'STAR_PLATINUM',
    'KING_CRIMSON',
    'GOLD_EXPERIENCE',
    'STICKY_FINGERS',
    'AEROSMITH_BURST',
    'AEROSMITH_VECTOR',
    'EMPEROR_CIRCUIT',
    'EMPEROR_LOCK',
    'CREAM_VECTOR',
    'CREAM_VOID',
    'KILLER_QUEEN',
  ],
};

const Map<String, List<String>> pocRareNamePools = {
  'godzilla': [
    'CRAZY_DIAMOND_PULSE',
    'CRAZY_DIAMOND_ECHO',
    'SILVER_CHARIOT_ECHO',
    'SILVER_CHARIOT_TRACE',
    'SOFT_MACHINE_CORE',
    'SOFT_MACHINE_DRIFT',
    'PEARL_JAM_SIGNAL',
    'PEARL_JAM_BLOOM',
    'WHITE_ALBUM_TRACE',
    'WHITE_ALBUM_FROST',
    'MOODY_BLUES_HUM',
    'MOODY_BLUES_ECHO',
    'BEACH_BOY_DRIFT',
    'BEACH_BOY_CURRENT',
  ],
  'cyber_godzilla': [
    'STAR_PLATINUM_VOID',
    'STAR_PLATINUM_CORE',
    'KING_CRIMSON_LOOP',
    'KING_CRIMSON_SKIP',
    'GOLD_EXPERIENCE_GLITCH',
    'STICKY_FINGERS_HACK',
    'STICKY_FINGERS_NULL',
    'KILLER_QUEEN_ZERO',
    'KILLER_QUEEN_CASCADE',
  ],
};

const Map<String, List<String>> pocLegendaryNamePools = {
  'cyber_godzilla': [
    'GOLD_EXPERIENCE_REQUIEM',
  ],
};

/// Returns all valid designations for [kaijuType] (used by tests and validation).
List<String> getPoolForKaijuType(String kaijuType) {
  final normalized = pocCommonNamePools.containsKey(kaijuType)
      ? kaijuType
      : 'godzilla';
  return [
    ...pocCommonNamePools[normalized]!,
    ...pocRareNamePools[normalized]!,
    ...?pocLegendaryNamePools[normalized],
  ];
}

/// Generates a random JoJo-inspired designation for [kaijuType] using the
/// 60% common / 35% rare / 5% legendary rarity distribution.
/// Falls back to `'godzilla'` pool for unknown types.
String generateKaijuName(String kaijuType, {Random? random}) {
  final rng = random ?? Random();
  final normalized = pocCommonNamePools.containsKey(kaijuType)
      ? kaijuType
      : 'godzilla';

  final roll = rng.nextDouble();
  final legendaryPool = pocLegendaryNamePools[normalized];
  final rarePool = pocRareNamePools[normalized]!;
  final commonPool = pocCommonNamePools[normalized]!;

  if (roll >= 0.95 && legendaryPool != null && legendaryPool.isNotEmpty) {
    return legendaryPool[rng.nextInt(legendaryPool.length)];
  } else if (roll >= 0.60 && rarePool.isNotEmpty) {
    return rarePool[rng.nextInt(rarePool.length)];
  } else {
    return commonPool[rng.nextInt(commonPool.length)];
  }
}
