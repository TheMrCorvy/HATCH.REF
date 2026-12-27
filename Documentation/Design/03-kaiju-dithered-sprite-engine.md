# Design: 03 1-Bit Dithered Sprite Engine (Flame)

This document details the multi-frame bitmap spritesheet data structures, high-framerate animation engine, and character rendering rules for digital kaijus in the **Unix Tamagotchi**, utilizing Flame.

---

## 1. 1-Bit Dithered Sprite Design Rules

1. **Pixel Art Format**: Kaijus are drawn as authentic pixel art using PNG sprite sheets, rather than ASCII text characters.
2. **Procedural Pixel-Art Fallback (PoC)**: When PNG sprite sheet assets (`assets/sprites/kaijus/*.png`) are not yet present on disk during the PoC, the engine automatically falls back to `ProceduralKaijuComponent` and `ProceduralScenarioLayerComponent` — Flame components that render multi-frame grayscale pixel-art representations of `pipscale`, `boltbud`, and room props directly onto the 256×256 Flame `Canvas` so the Bayer dithering shader processes them identically to bitmap sheets.
3. **Animation Sheets**: Every Kaiju has a PNG sprite sheet (or procedural frame sequence) containing all frames for its animation states (idle, eating, sleeping, rampaging/playing), organized in a consistent grid.
4. **Framerate**: The default presentation targets **30+ FPS**. The room clock changes illumination independently of the Flame loop.
5. **Visual Standard**: The aesthetic benchmark is defined by `Desing References/Godzila.webp`, depicting a stepped silhouette looming over urban skyscrapers while unleashing a dithered cone of atomic breath.
6. **Rendering Pipeline**: Sprites are drawn in a Flame game viewport at a low virtual resolution (e.g., 256×256) and upscaled using nearest-neighbor filtering to achieve crisp, chunky pixels. Shading, volume, and energy blasts are processed via a Bayer dithering fragment shader.

---

## 2. Sprite definitions and viewport

[KaijuDefinition](../../apps/mobile/lib/core/sprite_engine/kaiju_definition.dart) identifies each specimen type and its visual assets. [The procedural renderer](../../apps/mobile/lib/core/sprite_engine/procedural_pixel_renderer.dart) supplies the PoC frames while PNG sheets are absent. Keep the three core action sequences and idle available without a network connection.

[KaijuGame](../../apps/mobile/lib/core/dither_engine/kaiju_game.dart) owns the Flame scene. The room wraps it in [DitheredViewport](../../apps/mobile/lib/core/dither_engine/dithered_viewport.dart) and overlays the terminal controls at native resolution. See [Design/06](06-1bit-dithering-rendering-pipeline.md) for shader and palette bindings.

The [sprite loader](../../apps/mobile/lib/core/sprite_engine/sprite_sheet_loader.dart) uses a dedicated image cache rooted at `assets/sprites/`. Only the latest specimen request may install a component. Earlier loads could finish after a switch and add a second specimen. Action changes reuse the selected sheet and anchor. Each definition builds independent animation data from the shared row layout.

Each accepted action advances an in-memory revision. This restarts the animation
when a player repeats the same action state. The revision is transient and is
not saved.

The [scene layer](../../apps/mobile/lib/core/sprite_engine/procedural_room.dart) dispatches the active plugin on a bottom-aligned 256 × 256 stage. Each plugin places the 128-square specimen frame independently. The city uses the street anchor (128, 180), with the curb at y = 224 and standing feet at y = 232. [UpperSky](../../apps/mobile/lib/core/sprite_engine/upper_sky.dart) fills the space above the square on portrait phones. The city already draws the sun or moon inside its stage, so its upper extension adds only clouds or stars. The room uses [CelestialSkyResources](../../apps/mobile/lib/core/sprite_engine/celestial_sky_resources.dart) in that band to draw the same sky as the city, including the striped sun, crescent, clouds, birds, stars and shooting stars. Short bands reduce the height of the arc while keeping the celestial shapes round. Square viewports have no extra band. The previous city-only painter left the room’s upper band empty when the window was removed.

The city plugin renders the layered skyline with rooftop antennas, windows, foreground buildings, road markings, clouds, birds and a striped sun by day and a crescent and stars at night. [RoomLighting](../../apps/mobile/lib/core/sprite_engine/room_lighting.dart) maps the clock to a left-to-right arc between the scenario's sunrise and sunset and a second moon arc spanning midnight. Daylight changes the sky, skyline, lit windows and specimen shading. Keep the two palette colors fixed. [KaijuPixels](../../apps/mobile/lib/core/sprite_engine/kaiju_pixels.dart) draws the same 32-cell silhouette in the room, city and still portraits. Use the original PoC silhouettes throughout. The [profile](../../apps/mobile/lib/core/sprite_engine/kaiju_face.dart) has a stepped snout, narrow eye and two teeth. Both specimens have four jagged dorsal plates, a striped chest, tucked claws, block feet and a tapered tail with a continuous highlight. Boltbud adds a steel crown and cheek, a wider eye and brighter armor. Restore the original grayscale scale and steel values of 59 and 125 at night and 80 and 160 at noon. Portraits map the same noon values into the active palette. Idle breathing and tail motion continue independently of action restarts. The Bayer filter still determines the final two colors.

### City action choreography

Use the same normalized action progress for street position, stride, scenery and pose. The manifest supplies the duration. Restart the foreground on an accepted tap. Previously the beam expanded and retracted twice with a rounded tip and nothing reacted at the other end.

- During Eat the street tracks the walk to the left while the sky stays fixed. The power station has twin cooling towers, steam, a trefoil and a core cradle. Lift one bright core from the cradle to the open jaw, bite down, swallow, then turn and retrace the walk. End facing left at (128, 180).
- During Play brace and light the dorsal plates from tail toward neck. Open the jaw and project a bright straight core with a stepped corona and trailing streaks. Hit the left tower 30% into the action. Cut the beam off from the mouth outward. Collapse buildings in a wave with fragments and dust.
- After impact, advance repairs by elapsed real time per specimen, independent of care, the adjustable sky clock and navigation. Restore the skyline in stages with workers, girders and cranes. A fresh impact restarts demolition from the current skyline. Keep damage cosmetic and session-local.

### Overhead room and travel

[MainRoomSceneRenderer](../../apps/mobile/lib/plugins/main_room/main_room_scene_renderer.dart) draws a continuous perimeter around a plank floor, with a bed at upper right, a cristal at upper left and a workstation below it. Show the monitor edge and stand, keyboard, mouse and cup on the desktop. Leave a gap to the separate chair with a curved back, seat, casters and armrests. Keep the indoor scene windowless. Furniture shadows and floor contrast preserve silhouettes through the Bayer filter by day and night.

The [room layout](../../apps/mobile/lib/plugins/main_room/main_room_layout.dart) shares the mattress rectangle, doorway width and fixed hinge with the animation. The visible curled body sits about 28 pixels below its sprite origin. Centering the transparent frame previously left the tail and paws off the bed. The mattress spans 134 × 76 pixels from (98, 29). Place the resting frame at (165, 39), with the snout over the left pillow. The standing anchor (168, 180) leaves the desk and chair clear.

For a scenario change, finish any wake motion, walk fully offstage and fade to black. Swap the scene while covered. Ease the city exit left and step in from 60 stage pixels to the right during the return fade. Drive footfalls from travel distance so the gait slows with the body. Ease the opacity of each fade. The room door swings inward through 90 degrees around its right jamb at (238, 256). The 64-pixel leaf and its handle turn together. Keep the threshold fixed and draw an uninterrupted wall with no door markings when closed.

On departure, swing the tail behind the hips and turn the face toward the opening as the door opens during the first fifth of the exit. Then step from the aisle to the opening at x = 206 and walk down. On return, start the swing during the fade and walk up through the fully opened door. Cross the threshold and step clear of the swing during the first 60% of `closing_door`. Close behind the tail and turn back to the resting orientation. The [overhead gait](../../apps/mobile/lib/core/sprite_engine/kaiju_overhead.dart) uses three pixels per block to clear the door. Keep both arms tucked at fixed offsets while the two feet alternate, the head bobs and the tail sways. Each phase derives its position from elapsed time, so the room cannot inherit the offstage city position. Rebuilding the same phase preserves its progress. When deployment changes, key the viewport by companion ID. Switching back to a traveler previously restarted its walk or showed a completed fade. Resume walks, door positions and fades using that companion's elapsed phase time. Clamp elapsed time to the configured duration. The room's adjustable display clock never drives travel.

The manifest controls the timing. The bundled exit lasts 2,200 ms with a 2,000 ms minimum. Each fade lasts 800 ms and the return crossing and closure share 1,200 ms.

### Sleep and waking

The [motion module](../../apps/mobile/lib/core/sprite_engine/sleep_motion.dart) interprets the bundled sleep sequence. Its entry lasts 3.2 seconds by default. Spend the first 62% on six steps along a shallow arc toward the bed. Lift over the edge and land at (165, 78) so the crown clears the wall. Then tuck the legs, fold the ridge, lower the head to the pillow and curve the tail across the paws. Keep all resting pixels, including the drifting sleep mark, inside the mattress during breathing. Previously a flip midway through the oval reversed the silhouette and waking slid the curled body away from the bed. Loading an existing sleeper resumes any remaining entry motion, then rests curled up. On waking, open the visible eye, unfold in place and retrace the completed approach over the configured 1.8 seconds. When Energy fills, use the same rise from bed while the game is already idle. Keep the door closed and return to the standing position. A newly mounted viewport shows the awake companion. Interrupting entry preserves the starting pose. Changing the clock never restarts a sequence. The movement proportions and pixel coordinates belong to the drawing, while the manifest owns timing. See [care](../Features/01-core-kaiju-actions.md) for persistence and eligibility.

The [room scene](../../apps/mobile/lib/features/room/logic/room_scene.dart) supplies the remaining walk and curl time when the viewport opens or the app resumes. A trip keeps the remaining entry time at wake start in memory until the walk begins. When switching back or reopening Room during wake, reconstruct the previous curl and apply elapsed wake time. Previously a fresh component could appear in the aisle before the wake finished. If Flame missed frames while the phone was asleep, advance to the current pose without rewinding the transition or restarting the walk.

### Offline scene verification

The [shader pixel test](../../apps/mobile/test/widget/room_shader_test.dart) compares every rendered pixel of a 256 × 353 gradient against the reference Bayer matrix, including the extended sky. The [room art tests](../../apps/mobile/test/widget/room_art_test.dart) check the day and night sky against the shared renderer, the hinged door at three angles and the arms and feet at opposite steps. The [room layout test](../../apps/mobile/test/unit/core/sprite_engine/main_room_layout_test.dart) checks both directions of travel, door clearance, the room anchor and every visible sleeping pixel for each specimen. The [pose test](../../apps/mobile/test/unit/core/sprite_engine/procedural_pixel_renderer_test.dart) mounts each procedural type with the Flame tester, advances each action and checks the legacy street anchor against the bundled manifest. With the installed `flame_test 1.19.2` and `flame 1.38.2`, the package entrypoint exports a debug text renderer that fails to implement `TextRenderer.copyWithPaint`. The Flame tests import the tester module directly. Recheck the public entrypoint on dependency updates. The production game uses the standard Flame imports.

## 3. Future sprite sheets

Use the registered type’s frame dimensions, frame order and timing for each supported state. Resolve the lifecycle sprite pool from Phase 3 onward. When switching actions, replace the animation on the existing component and retain its scenario anchor. Respect layer priorities from [Plugins/04](../Plugins/04-scenarios-and-environments.md). Apply nearest-neighbor filtering and the active palette through the same viewport used for procedural frames.
