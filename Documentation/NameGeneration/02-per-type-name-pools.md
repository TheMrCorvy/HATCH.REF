# Name generation by type

The [offline generator](../../apps/mobile/lib/core/naming/kaiju_name_generator.dart) samples one of 41 original designations. Keep the rhythm of a dramatic title and the indirect hints of mending a stone, skipping a beat or pausing time. Avoid direct character, ability, band and song names. Use uppercase words joined by underscores.

## Pipscale

A giant reptile with jagged dorsal plates and atomic breath. Use growth, mineral and repair motifs.

### Common (60%)

```text
MENDING_OPAL
TIN_LANCE
ACORN_RELAY
CLOVER_CHIME
SPROUT_SIGNAL
VELVET_GEODE
```

### Rare (40%)

```text
MENDING_OPAL_PULSE
MENDING_OPAL_ECHO
TIN_LANCE_TWIRL
TIN_LANCE_TRACE
VELVET_GEODE_CORE
VELVET_GEODE_DRIFT
SHELL_CHORD_PING
SHELL_CHORD_BLOOM
SNOW_GROOVE_RIM
SNOW_GROOVE_MELT
DUSK_TAPE_HUM
DUSK_TAPE_ECHO
TIDAL_REEL_DRIFT
TIDAL_REEL_TUG
```

## Boltbud

An armored kaiju with a steel crown and built-in laser. Use clockwork, orbit and rhythm motifs.

### Common (60%)

```text
ORBIT_BRASS
RUBY_SKIP
GILDED_SEED
ZIPPER_SPARK
SKY_RATCHET
JET_BOBBIN
CROWN_PISTON
REGAL_COIL
HOLLOW_FUSE
POCKET_VOID
FIZZ_THIMBLE
```

### Rare (35%)

```text
ORBIT_BRASS_PAUSE
ORBIT_BRASS_CORE
RUBY_SKIP_LOOP
RUBY_SKIP_BEAT
GILDED_SEED_ARC
ZIPPER_SPARK_RUSH
ZIPPER_SPARK_NULL
FIZZ_THIMBLE_POP
FIZZ_THIMBLE_FUSE
```

### Legendary (5%)

```text
GILDED_SEED_ENCORE
```

## Save compatibility

On decode, the [offline migration](../../apps/mobile/lib/core/naming/legacy_companion.dart) maps the two former type keys and each exact old generated name to a stable equivalent in its original tier. Other strings, including custom names, remain unchanged. IDs, deployment, balances, stats and checkpoints are independent of these labels. The normal next save writes the updated values. Boot already rebuilds the log from the welcome message and restored mood.

## Future catalog ideas

Keep the proposed volcanic flier, storm titan and luminous moth outside the PoC. Future pools can use flight and ember motifs (`THERMAL_PIERCER`, `PYRO_CASCADE`), gravity and storms (`GRAVITY_CURRENT`, `TRI_CORE_SURGE`), or scales and rebirth (`EMERALD_COIL`, `ANCIENT_PULSE_NODE`). These examples do not register any new specimens.

## Extending pools

Define a personality and choose evocative motifs. Compose at least eight names, with four or more two-token common names, three or more three-token rare names and at most one three-to-five-token legendary name. Check for duplicates, explicit references and formatting. Update the offline pools and their tests together. For Phase 2, populate the server name pools described in the [overview](01-name-generation-overview.md).
