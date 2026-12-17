import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

/// Procedural pixel-art fallback component for scenario layers when PNG assets
/// are not yet bundled in `assets/sprites/scenarios/`.
/// Draws in grayscale luminance values (0.0..1.0) so `bayer_dither.frag` converts
/// shaded regions into authentic 1-bit ordered Bayer dither patterns.
class ProceduralScenarioLayerComponent extends PositionComponent {
  final String layerKey;

  ProceduralScenarioLayerComponent({
    required this.layerKey,
    required Vector2 position,
    required Vector2 size,
    required int priority,
  }) : super(position: position, size: size, priority: priority);

  @override
  void render(Canvas canvas) {
    const double px = 4.0; // Chunky 4x4 virtual pixel blocks on 256x256 canvas
    final lightBg = Paint()
      ..color = const Color(0xFFE8E4D5)
      ..isAntiAlias = false;
    final midShade = Paint()
      ..color = const Color(0xFF888888)
      ..isAntiAlias = false;
    final darkInk = Paint()
      ..color = const Color(0xFF141512)
      ..isAntiAlias = false;

    if (layerKey.contains('wall') ||
        layerKey.contains('bg') ||
        layerKey.contains('room')) {
      // Fill light background
      canvas.drawRect(Offset.zero & size.toSize(), lightBg);

      // Draw containment floor horizon & shaded floor grid (luminance 0.55 -> dithered!)
      canvas.drawRect(const Rect.fromLTWH(0, 196, 256, 60), midShade);
      canvas.drawRect(const Rect.fromLTWH(0, 192, 256, px), darkInk);

      // Draw skyline silhouette & containment props (matching Godzila.webp & habitat lore)
      // Left: Oversized containment bed & industrial pipe
      canvas.drawRect(const Rect.fromLTWH(12, 168, 52, 24), darkInk);
      canvas.drawRect(const Rect.fromLTWH(16, 172, 44, 12), midShade);

      // Right: Oversized study desk & skyline buildings
      final buildingHeights = [44.0, 68.0, 36.0, 84.0, 56.0, 64.0];
      for (int i = 0; i < buildingHeights.length; i++) {
        final bx = 160.0 + i * 15.0;
        final bh = buildingHeights[i];
        final by = 192.0 - bh;
        canvas.drawRect(Rect.fromLTWH(bx, by, 12.0, bh), darkInk);
        // Building lit windows
        for (double wy = by + 6; wy < 186; wy += 8) {
          canvas.drawRect(Rect.fromLTWH(bx + 3, wy, 3, 4), lightBg);
          canvas.drawRect(Rect.fromLTWH(bx + 7, wy, 3, 4), lightBg);
        }
      }
    }
  }
}

/// Procedural multi-frame pixel-art Kaiju component used automatically when
/// `assets/sprites/kaijus/<type>_spritesheet.png` is not present on disk.
/// Produces shaded luminance gradients for dorsal plates, armour, and atomic breath
/// so `bayer_dither.frag` renders the exact 1-bit dithered look of `Godzila.webp`.
class ProceduralKaijuComponent extends PositionComponent {
  final String kaijuType;
  String actionState;
  double _elapsed = 0.0;

  ProceduralKaijuComponent({
    required this.kaijuType,
    this.actionState = 'idle',
    Vector2? position,
  }) : super(
          position: position ?? Vector2(128, 148),
          size: Vector2(128, 128),
          anchor: Anchor.center,
          priority: 50,
        );

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
  }

  @override
  void render(Canvas canvas) {
    final frame = (_elapsed * 6.0).floor();
    final breathBob = (frame % 2 == 0) ? 0.0 : 4.0;
    final isCyber = kaijuType == 'cyber_godzilla';

    final darkInk = Paint()
      ..color = const Color(0xFF101010)
      ..isAntiAlias = false;
    final midGray = Paint()
      ..color = const Color(0xFF6E6E6E)
      ..isAntiAlias = false;
    final lightGray = Paint()
      ..color = const Color(0xFFB5B5B5)
      ..isAntiAlias = false;
    final highlight = Paint()
      ..color = const Color(0xFFF2F2F2)
      ..isAntiAlias = false;

    void drawBlock(double gx, double gy, double gw, double gh, Paint paint) {
      canvas.drawRect(
          Rect.fromLTWH(gx * 4.0, gy * 4.0 + breathBob, gw * 4.0, gh * 4.0),
          paint);
    }

    if (actionState == 'sleeping') {
      // Dormant coiled posture on the habitat floor
      drawBlock(6, 20, 18, 7, darkInk);
      drawBlock(8, 21, 14, 4, isCyber ? midGray : darkInk);
      // Closed eye slit
      drawBlock(7, 22, 3, 1, highlight);
      // Dorsal fins resting
      drawBlock(12, 18, 3, 2, midGray);
      drawBlock(16, 18, 3, 2, midGray);
      drawBlock(20, 19, 3, 2, midGray);
      // Floating dithered sleep smoke / Zzz puffs
      final puffOffset = (frame % 4).toDouble();
      drawBlock(5 - puffOffset, 15 - puffOffset, 2, 2, midGray);
      drawBlock(3 - puffOffset, 12 - puffOffset, 3, 2, lightGray);
      return;
    }

    // Upright saurian/cyber titan silhouette (32x32 virtual blocks @ 4px each = 128x128)
    // Tail sweeping right
    final tailSwing = (frame % 4 < 2) ? 0.0 : 1.0;
    drawBlock(20, 22 - tailSwing, 6, 4, darkInk);
    drawBlock(25, 20 - tailSwing, 4, 3, darkInk);

    // Massive legs & claws
    drawBlock(11, 22, 5, 6, darkInk);
    drawBlock(16, 22, 5, 6, darkInk);
    drawBlock(9, 27, 4, 2, darkInk);
    drawBlock(14, 27, 4, 2, darkInk);

    // Torso & chest armor
    drawBlock(11, 11, 9, 12, darkInk);
    if (isCyber) {
      // Mecha chest triple-reactor ports (matching Mecha+Godzila.png)
      drawBlock(12, 13, 6, 8, lightGray);
      drawBlock(13, 15, 1, 2, darkInk);
      drawBlock(15, 15, 1, 2, darkInk);
      drawBlock(17, 15, 1, 2, darkInk);
    } else {
      // Shaded saurian belly scales (dithered by Bayer matrix)
      drawBlock(11, 14, 3, 7, midGray);
    }

    // Jagged Dorsal Plates along the back (glowing when playing/rampaging)
    final finPaint =
        (actionState == 'playing' && frame % 2 == 0) ? lightGray : midGray;
    drawBlock(19, 8, 4, 3, darkInk);
    drawBlock(20, 9, 2, 1, finPaint);
    drawBlock(20, 12, 5, 3, darkInk);
    drawBlock(21, 13, 3, 1, finPaint);
    drawBlock(20, 16, 4, 3, darkInk);
    drawBlock(21, 17, 2, 1, finPaint);

    // Head, snout & jaw (facing left like Godzila.webp)
    drawBlock(8, 6, 9, 6, darkInk);
    if (isCyber) {
      drawBlock(9, 5, 4, 2, lightGray); // Mecha crest
      drawBlock(9, 7, 7, 4, midGray);
    }
    // Eye
    drawBlock(10, 7, 2, 2, highlight);

    // Arms & claws
    drawBlock(8, 13, 4, 3, darkInk);
    drawBlock(7, 15, 2, 2, darkInk);

    // Action-specific foreground animations
    if (actionState == 'eating') {
      // Open jaw devouring a compressed ball of human people (with stipple particles)
      drawBlock(7, 10, 5, 2, darkInk);
      final chomp = (frame % 2 == 0) ? 0.0 : 1.0;
      drawBlock(3 + chomp, 10, 4, 4, midGray);
      drawBlock(4 + chomp, 11, 2, 2, darkInk);
      // Stipple crumbs
      drawBlock(2, 14 + chomp, 1, 1, darkInk);
      drawBlock(5, 15, 1, 1, midGray);
    } else if (actionState == 'playing') {
      // Iconic dithered cone of Atomic Breath / Cyber Laser (matching Godzila.webp!)
      drawBlock(7, 10, 5, 2, darkInk);
      for (int bx = 0; bx < 9; bx++) {
        final spread = (9 - bx) * 0.85;
        final centerY = 12.0 + (9 - bx) * 0.7;
        // Multi-step grayscale gradient so Bayer 4x4 shader produces the exact stipple cone
        final lum = (0.20 + (bx / 9.0) * 0.55).clamp(0.15, 0.85);
        final gray = (lum * 255).round();
        final beamPaint = Paint()
          ..color = Color.fromARGB(255, gray, gray, gray)
          ..isAntiAlias = false;
        final jitter = math.sin(_elapsed * 18.0 + bx) * 0.6;
        drawBlock(
          bx.toDouble(),
          centerY - spread / 2 + jitter,
          1.2,
          spread,
          beamPaint,
        );
      }
    }
  }
}
