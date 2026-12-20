# Room layout and motion

## Step 1. Floor plan

In `apps/mobile/lib/plugins/main_room/`, draw the bed, desk and separate
chair from above. Clear the window and keep the bottom wall continuous
at zero door opening. Share the mattress and threshold coordinates with
the motion code. Fill the band above the room with the city's shared
`CelestialSkyResources` through `lib/core/sprite_engine/upper_sky.dart`.
Keep the city extension free of duplicate suns and moons.

> **Next step** — [Step 2](#step-2-travel-and-rest)

## Step 2. Travel and rest

In `apps/mobile/lib/core/dither_engine/kaiju_game.dart`, place the kaiju
by scenario and transition progress. Enter from below during the return
from the city, close the door after the tail clears it and align the curled
body with the mattress. Pivot one rigid door inward around the right jamb.
Keep the arms stationary during the overhead walk and animate the two feet.
Route both paths clear of the door’s sweep and preserve the city walk,
fades and configured timings.

> **Next step** — [Step 3](#step-3-verification-and-documentation-sync)

## Step 3. Verification and documentation sync

From `apps/mobile/`, run `flutter analyze --no-pub` and `flutter test --no-pub`.
Check the shared sky, door angles and foot motion in
`test/widget/room_art_test.dart`. Inspect portrait views at both lighting
extremes and the bottom threshold during travel.

> **Final step — Documentation sync and verification**  
> Reconcile the implementation and the governing specifications linked in
> [the entrypoint](README.md).
