# Design: 06 1-Bit Dithering Rendering Pipeline

This document details the graphics rendering pipeline for the **Unix Tamagotchi**, focusing on how high-resolution UI and low-resolution 1-bit dithered pixel art are combined using Flame, fragment shaders, and Flutter's compositing engine.

---

## 1. Architectural Overview: Two-Layer Compositing

To achieve the "Tactical 1-Bit Cyber-Specimen OS" aesthetic without sacrificing UI legibility, the app uses a strict two-layer compositing architecture:

1. **Layer 1: The Kaiju Scene (SubViewport)**
    - Managed by Flame.
    - Sprites (Kaijus, city ruins, habitat props) and backgrounds are rendered into an off-screen buffer at a very low virtual resolution (e.g., 256×256).
    - A custom Fragment Shader (GLSL/FLSL) is applied to this buffer to perform Ordered Bayer Dithering. The visual standard is defined by `Desing References/Godzila.webp`, where Godzilla's saurian silhouette, dorsal plates, and atomic breath beam render crisply through the 1-bit dither matrix.
    - The result is then upscaled to the device screen size using **Nearest-Neighbor** filtering to ensure crisp, chunky pixels.
2. **Layer 2: The Flutter UI Overlay**
    - Managed by Flutter's standard widget tree.
    - Renders exactly at native device resolution.
    - Handles crisp monospace typography, terminal borders, and user interactions.

```mermaid
flowchart TD
    subgraph Layer1["Layer 1: Flame SubViewport (Low-Res)"]
        Sprites["High-Color Bitmap Sprites"]
        BG["Background / Scenario"]
        Buffer["Off-screen capture (256x256 virtual grid)"]
        Shader["Fragment Shader (Bayer Dither + Color Mapping)"]
        Upscale["Nearest-Neighbor Upscale"]

        Sprites --> Buffer
        BG --> Buffer
        Buffer --> Shader
        Shader --> Upscale
    end

    subgraph Layer2["Layer 2: Flutter UI Overlay (Native-Res)"]
        TerminalText["Terminal Monospace Text"]
        UIBorders["Bracket Buttons & Hazard Stripes"]
    end

    Upscale --> Compositor["Flutter Compositor"]
    TerminalText --> Compositor
    UIBorders --> Compositor
    Compositor --> Display["Device Screen"]
```

---

## 2. Mathematical Foundation: Ordered Bayer Dithering

Why Ordered Dithering? We chose **Ordered Bayer Matrix Dithering** over error-diffusion algorithms like Floyd-Steinberg because ordered dithering is purely a screen-space operation. It can be executed entirely in parallel within a fragment shader, making it extremely highly performant on mobile GPUs.

### The Formula

For a given Bayer matrix $M$ of size $N \times N$, the normalized threshold for a pixel at screen coordinate $(x, y)$ is:

$$ threshold = \frac{M_N(x \bmod N, y \bmod N)}{N^2} $$

The pixel color is then determined by comparing its bias-adjusted, clamped luminance to this threshold:

$$ Color = \begin{cases} Color_{light} & \text{if } Luminance > threshold \\ Color_{dark} & \text{otherwise} \end{cases} $$

### Screen-Space vs Sprite-Space UVs

Crucially, the modulo operation $(x \bmod N, y \bmod N)$ is calculated using **screen-space coordinates**, not sprite-space UVs. This ensures that as sprites move or animate across the screen, they "swim" through a fixed screen-space checkerboard pattern, maintaining the structural illusion of a physical LCD matrix.

---

## 3. Shader Implementation (GLSL / FLSL — Impeller AOT Compatible)

The dithering is handled via a Flutter Fragment Shader (`assets/shaders/bayer_dither.frag`) registered under `flutter.shaders` in `pubspec.yaml`.

> **Impeller Compatibility Note**: To support AOT compilation across both Vulkan/Metal Impeller and Skia backends without dynamic array-indexing restrictions, the 4×4 Bayer threshold is resolved via a helper function (`bayer4x4`) and supports a runtime `uLuminanceBias` uniform driven by [room lighting](../../apps/mobile/lib/core/sprite_engine/room_lighting.dart).

Use the [registered shader source](../../apps/mobile/assets/shaders/bayer_dither.frag) for the exact matrix and sampling logic. It guards against zero resolution, maps alpha below 0.1 to the light color and uses a 256-pixel-wide screen-space grid. The virtual pixel pitch is width / 256 in both axes. Anchor the matrix at the bottom of the frame so adding sky above the 256-square stage leaves the scene unchanged. The clock drives the grayscale scene before compositing. The shader adds a small scene-wide bias from −0.08 in darkness to 0 in full daylight to retain contrast on both sprite paths. The old linear brightness bias would have made late evening the brightest time.

---

## 4. Off-Screen Render-to-Texture & Flame Integration

To composite the Flame `GameWidget` through `bayer_dither.frag` with crisp nearest-neighbor upscaling:

1. **Load the Shader**: Use `FragmentProgram.fromAsset('assets/shaders/bayer_dither.frag')` to load the AOT-compiled shader.
2. **Capture each frame**. The [shader filter](../../apps/mobile/lib/core/dither_engine/dither_shader_filter.dart) owns the repaint boundary. Set `GameWidget.addRepaintBoundary` to false so Flame invalidates the filter on every frame. A separate child boundary previously allowed animation to advance while the sampled image stayed unchanged. Finish the off-screen painting context including the upper sky before capturing its temporary offset layer at logical viewport size.
3. **Bind the texture**. Sampler 0 receives the captured image. Float indices 0–1 hold logical size, 2–5 background RGBA, 6–9 foreground RGBA and 10 luminance bias. Both alpha values are 1.
4. **Draw and release**. Translate to the viewport origin and use `FilterQuality.none`. Use the same grayscale sky clear color above and inside the stage to avoid a dithered seam. Restore the canvas and release the layer handle, shader and image even if drawing fails. Keep the same game mounted and paint directly while the program loads or if capture or filtering fails.
