import 'dart:math';

/// Designations grouped by specimen type and rarity.
const Map<String, List<String>> commonNamePools = {
  'pipscale': [
    'MENDING_OPAL',
    'TIN_LANCE',
    'ACORN_RELAY',
    'CLOVER_CHIME',
    'SPROUT_SIGNAL',
    'VELVET_GEODE',
  ],
  'boltbud': [
    'ORBIT_BRASS',
    'RUBY_SKIP',
    'GILDED_SEED',
    'ZIPPER_SPARK',
    'SKY_RATCHET',
    'JET_BOBBIN',
    'CROWN_PISTON',
    'REGAL_COIL',
    'HOLLOW_FUSE',
    'POCKET_VOID',
    'FIZZ_THIMBLE',
  ],
};

const Map<String, List<String>> rareNamePools = {
  'pipscale': [
    'MENDING_OPAL_PULSE',
    'MENDING_OPAL_ECHO',
    'TIN_LANCE_TWIRL',
    'TIN_LANCE_TRACE',
    'VELVET_GEODE_CORE',
    'VELVET_GEODE_DRIFT',
    'SHELL_CHORD_PING',
    'SHELL_CHORD_BLOOM',
    'SNOW_GROOVE_RIM',
    'SNOW_GROOVE_MELT',
    'DUSK_TAPE_HUM',
    'DUSK_TAPE_ECHO',
    'TIDAL_REEL_DRIFT',
    'TIDAL_REEL_TUG',
  ],
  'boltbud': [
    'ORBIT_BRASS_PAUSE',
    'ORBIT_BRASS_CORE',
    'RUBY_SKIP_LOOP',
    'RUBY_SKIP_BEAT',
    'GILDED_SEED_ARC',
    'ZIPPER_SPARK_RUSH',
    'ZIPPER_SPARK_NULL',
    'FIZZ_THIMBLE_POP',
    'FIZZ_THIMBLE_FUSE',
  ],
};

const Map<String, List<String>> legendaryNamePools = {
  'boltbud': ['GILDED_SEED_ENCORE'],
};

String _namePoolKey(String type) =>
    commonNamePools.containsKey(type) ? type : 'pipscale';

/// Returns all valid designations for [kaijuType] (used by tests and validation).
List<String> getPoolForKaijuType(String kaijuType) {
  final normalized = _namePoolKey(kaijuType);
  return [
    ...commonNamePools[normalized]!,
    ...rareNamePools[normalized]!,
    ...?legendaryNamePools[normalized],
  ];
}

/// Generates a random themed designation for [kaijuType] using the
/// 60% common, 35% rare and 5% legendary split. Without a legendary
/// pool, the top 5% also draws from the rare tier.
/// Falls back to `'pipscale'` pool for unknown types.
String generateKaijuName(String kaijuType, {Random? random}) {
  final rng = random ?? Random();
  final normalized = _namePoolKey(kaijuType);

  final roll = rng.nextDouble();
  final legendaryPool = legendaryNamePools[normalized];
  final rarePool = rareNamePools[normalized]!;
  final commonPool = commonNamePools[normalized]!;

  if (roll >= 0.95 && legendaryPool != null && legendaryPool.isNotEmpty) {
    return legendaryPool[rng.nextInt(legendaryPool.length)];
  } else if (roll >= 0.60 && rarePool.isNotEmpty) {
    return rarePool[rng.nextInt(rarePool.length)];
  } else {
    return commonPool[rng.nextInt(commonPool.length)];
  }
}
