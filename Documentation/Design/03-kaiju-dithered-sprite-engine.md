# Design: 03 1-Bit Dithered Sprite Engine (Flame)

This document details the multi-frame bitmap spritesheet data structures, high-framerate animation engine, and character rendering rules for digital kaijus in the **Unix Tamagotchi**, utilizing Flame.

---

## 1. 1-Bit Dithered Sprite Design Rules

1. **Pixel Art Format**: Kaijus are drawn as authentic pixel art using PNG sprite sheets, rather than ASCII text characters.
2. **Procedural Pixel-Art Fallback (PoC)**: When PNG sprite sheet assets (`assets/sprites/kaijus/*.png`) are not yet present on disk during the PoC, the engine automatically falls back to `ProceduralKaijuComponent` and `ProceduralScenarioLayerComponent` — Flame components that render multi-frame grayscale pixel-art representations of `godzilla`, `cyber_godzilla`, and room props directly onto the 256×256 Flame `Canvas` so the Bayer dithering shader processes them identically to bitmap sheets.
3. **Animation Sheets**: Every Kaiju has a PNG sprite sheet (or procedural frame sequence) containing all frames for its animation states (idle, eating, sleeping, rampaging/playing), organized in a consistent grid.
4. **Framerate**: The default presentation targets **30+ FPS**. The PoC shows 15, 30 or 60 Hz as a simulated diagnostic value. It does not throttle the Flame loop.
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

The [room layer](../../apps/mobile/lib/core/sprite_engine/procedural_room.dart) and procedural specimen reuse their own paints across frames.

## 3. Future sprite sheets

Use the registered type’s frame dimensions, frame order and timing for each supported state. Resolve the lifecycle sprite pool from Phase 3 onward. When switching actions, replace the animation on the existing component and retain its scenario anchor. Respect layer priorities from [Plugins/04](../Plugins/04-scenarios-and-environments.md). Apply nearest-neighbor filtering and the active palette through the same viewport used for procedural frames.
