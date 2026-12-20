# Design: 03 1-Bit Dithered Sprite Engine (Flame)

This document details the multi-frame bitmap spritesheet data structures, high-framerate animation engine, and character rendering rules for digital kaijus in the **Unix Tamagotchi**, utilizing Flame.

---

## 1. 1-Bit Dithered Sprite Design Rules

1. **Pixel Art Format**: Kaijus are drawn as authentic pixel art using PNG sprite sheets, rather than ASCII text characters.
2. **Procedural Pixel-Art Fallback (PoC)**: When PNG sprite sheet assets (`assets/sprites/kaijus/*.png`) are not yet present on disk during the PoC, the engine automatically falls back to `ProceduralKaijuComponent` and `ProceduralScenarioLayerComponent` — Flame components that render multi-frame grayscale pixel-art representations of `godzilla`, `cyber_godzilla`, and room props directly onto the 256×256 Flame `Canvas` so the Bayer dithering shader processes them identically to bitmap sheets.
3. **Animation Sheets**: Every Kaiju has a PNG sprite sheet (or procedural frame sequence) containing all frames for its animation states (idle, eating, sleeping, rampaging/playing), organized in a consistent grid.
4. **Framerate**: The default presentation targets **30+ FPS**. The room clock changes illumination independently of the Flame loop.
5. **Visual Standard**: The aesthetic benchmark is defined by `Desing References/Godzila.webp`, depicting Godzilla looming over urban skyscrapers while unleashing a dithered cone of atomic breath.
6. **Rendering Pipeline**: Sprites are drawn in a Flame game viewport at a low virtual resolution (e.g., 256×256) and upscaled using nearest-neighbor filtering to achieve crisp, chunky pixels. Shading, volume, and energy blasts are processed via a Bayer dithering fragment shader.

---

## 2. Sprite definitions and viewport

[KaijuDefinition](../../apps/mobile/lib/core/sprite_engine/kaiju_definition.dart) identifies each specimen type and its visual assets. [The procedural renderer](../../apps/mobile/lib/core/sprite_engine/procedural_pixel_renderer.dart) supplies the PoC frames while PNG sheets are absent. Keep the three core action sequences and idle available without a network connection.

[KaijuGame](../../apps/mobile/lib/core/dither_engine/kaiju_game.dart) owns the Flame scene. The room wraps it in [DitheredViewport](../../apps/mobile/lib/core/dither_engine/dithered_viewport.dart) and overlays the terminal controls at native resolution. See [Design/06](06-1bit-dithering-rendering-pipeline.md) for shader and palette bindings.

The [sprite loader](../../apps/mobile/lib/core/sprite_engine/sprite_sheet_loader.dart) uses a dedicated image cache rooted at `assets/sprites/`. Only the latest specimen request may install a component. Earlier loads could finish after a switch and add a second specimen. Action changes reuse the selected sheet and anchor. Each definition builds independent animation data from the shared row layout.

Each accepted action advances an in-memory revision. This restarts the animation
when a player repeats the same action state. The revision is transient and is
not saved.

The [room layer](../../apps/mobile/lib/core/sprite_engine/procedural_room.dart) and procedural specimen reuse grayscale paints across frames. The previous centered square left unused space beneath its floor on tall phones. Room bottom-aligns the square. The [upper sky](../../apps/mobile/lib/core/sprite_engine/upper_sky.dart) continues its sky tone and stars above the square on tall screens. This fills the previously blank band without stretching the specimen or moving the feet. The curled tail has a brighter rim for separation from the body at night. On its 256 × 256 grid the curb moved down from y = 192 to y = 224. The shared center anchor for both procedural and sheet sprites is (128, 180). The 128-square frame places the standing feet at y = 232. Breathing moves the upper body while the feet and shadow stay planted.

The city plugin renders the layered skyline with rooftop antennas, windows, foreground buildings, road markings, clouds, birds and a striped sun by day and a crescent and stars at night. The main-room plugin renders a separate indoor scene with a bed, desk, trapezoid window and exit door. Both use the same 256 × 256 virtual stage. Bed and desk footprints match the kaiju's 128-pixel visual width; the window is wider to show more sky. [RoomLighting](../../apps/mobile/lib/core/sprite_engine/room_lighting.dart) maps the clock to a left-to-right arc between the scenario's sunrise and sunset and a second moon arc spanning midnight. Daylight changes the sky, skyline, lit windows and specimen shading. Keep the two palette colors fixed. The two kaiju share stepped jaws, claws, a swaying tail and dorsal plates with distinct organic shading or cyber armor. Eating, sleeping and playing retain separate poses and effects. The Bayer filter still determines the final two colors.

When an action belongs to another scenario, `ScenarioEngine` first sets the kaiju to `walking_out`. The left-facing kaiju steps its legs and bobs while walking left off the stage. The app fades the scene to black, swaps scenario state while covered, then fades the destination back in. For Sleep, the room door closes before the existing sleep entry curls the kaiju on the bed. Eat and Play leave it in the city. The exit has a configurable duration with a 2,000 ms minimum; PoC exit, scene fade and door timings are 2,200 ms, 800 ms and 1,200 ms.

The room scene is a top-down floor plan. Its tiled floor, wall boundary, trapezoid window, desk, bed and door are drawn as top surfaces. The bed is a 128 × 60 rectangle with its pillow at one end; the sleeping pose is centered over its mattress. `CelestialSkyResources` is shared with the city and clipped to the room window, so both scenes use identical sun, moon, star and shooting-star pixel art.

### Sleep and waking

The [motion module](../../apps/mobile/lib/core/sprite_engine/sleep_motion.dart) interprets the bundled sleep sequence. Its entry lasts 3.2 seconds by default. Walk an oval with alternating feet and a turn at each end, then tuck the legs and lower the head while curling the tail. The resting body breathes above the bed. Loading an existing sleeper resumes any remaining entry motion, then rests curled up. On waking, open the eye and rise from the current pose over up to 1.8 seconds before walking out. Changing the clock never restarts a sequence. The movement proportions and pixel coordinates belong to the drawing, while the manifest owns timing. See [care](../Features/01-core-kaiju-actions.md) for persistence and eligibility.

The [room scene](../../apps/mobile/lib/features/room/logic/room_scene.dart) supplies the remaining walk and curl time when the viewport opens or the app resumes. If Flame missed frames while the phone was asleep, advance to the current pose without rewinding the transition or restarting the walk.

### Offline scene verification

The [shader pixel test](../../apps/mobile/test/widget/room_shader_test.dart) compares every rendered pixel of a 256 × 353 gradient against the reference Bayer matrix, including the extended sky. The [pose test](../../apps/mobile/test/unit/core/sprite_engine/procedural_pixel_renderer_test.dart) mounts each procedural type with the Flame tester, advances each action and checks the default room anchor against the bundled manifest. With the installed `flame_test 1.19.2` and `flame 1.38.2`, the package entrypoint exports a debug text renderer that fails to implement `TextRenderer.copyWithPaint`. Only this test imports the tester module directly. Recheck the public entrypoint on dependency updates. The production game uses the standard Flame imports.

## 3. Future sprite sheets

Use the registered type’s frame dimensions, frame order and timing for each supported state. Resolve the lifecycle sprite pool from Phase 3 onward. When switching actions, replace the animation on the existing component and retain its scenario anchor. Respect layer priorities from [Plugins/04](../Plugins/04-scenarios-and-environments.md). Apply nearest-neighbor filtering and the active palette through the same viewport used for procedural frames.
