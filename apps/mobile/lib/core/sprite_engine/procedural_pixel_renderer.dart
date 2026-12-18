import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

export 'procedural_room.dart';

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

  final _darkInk = Paint()
    ..color = const Color(0xFF101010)
    ..isAntiAlias = false;
  final _midGray = Paint()
    ..color = const Color(0xFF6E6E6E)
    ..isAntiAlias = false;
  final _lightGray = Paint()
    ..color = const Color(0xFFB5B5B5)
    ..isAntiAlias = false;
  final _highlight = Paint()
    ..color = const Color(0xFFF2F2F2)
    ..isAntiAlias = false;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
  }

  void startAction(String action) {
    actionState = action;
    _elapsed = 0;
  }

  @override
  void render(Canvas canvas) {
    final frame = (_elapsed * 6.0).floor();
    final breathBob = (frame % 2 == 0) ? 0.0 : 4.0;
    final isCyber = kaijuType == 'cyber_godzilla';

    void drawBlock(double gx, double gy, double gw, double gh, Paint paint) {
      canvas.drawRect(
          Rect.fromLTWH(gx * 4.0, gy * 4.0 + breathBob, gw * 4.0, gh * 4.0),
          paint);
    }

    if (actionState == 'sleeping') {
      // Dormant coiled posture on the habitat floor
      drawBlock(6, 20, 18, 7, _darkInk);
      drawBlock(8, 21, 14, 4, isCyber ? _midGray : _darkInk);
      // Closed eye slit
      drawBlock(7, 22, 3, 1, _highlight);
      // Dorsal fins resting
      drawBlock(12, 18, 3, 2, _midGray);
      drawBlock(16, 18, 3, 2, _midGray);
      drawBlock(20, 19, 3, 2, _midGray);
      // Floating dithered sleep smoke / Zzz puffs
      final puffOffset = (frame % 4).toDouble();
      drawBlock(5 - puffOffset, 15 - puffOffset, 2, 2, _midGray);
      drawBlock(3 - puffOffset, 12 - puffOffset, 3, 2, _lightGray);
      return;
    }

    // Upright saurian/cyber titan silhouette (32x32 virtual blocks @ 4px each = 128x128)
    // Tail sweeping right
    final tailSwing = (frame % 4 < 2) ? 0.0 : 1.0;
    drawBlock(20, 22 - tailSwing, 6, 4, _darkInk);
    drawBlock(25, 20 - tailSwing, 4, 3, _darkInk);

    // Massive legs & claws
    drawBlock(11, 22, 5, 6, _darkInk);
    drawBlock(16, 22, 5, 6, _darkInk);
    drawBlock(9, 27, 4, 2, _darkInk);
    drawBlock(14, 27, 4, 2, _darkInk);

    // Torso & chest armor
    drawBlock(11, 11, 9, 12, _darkInk);
    if (isCyber) {
      drawBlock(12, 13, 6, 8, _lightGray);
      drawBlock(13, 15, 1, 2, _darkInk);
      drawBlock(15, 15, 1, 2, _darkInk);
      drawBlock(17, 15, 1, 2, _darkInk);
    } else {
      // Shaded saurian belly scales (dithered by Bayer matrix)
      drawBlock(11, 14, 3, 7, _midGray);
    }

    // Jagged Dorsal Plates along the back (glowing when playing/rampaging)
    final finPaint =
        (actionState == 'playing' && frame % 2 == 0) ? _lightGray : _midGray;
    drawBlock(19, 8, 4, 3, _darkInk);
    drawBlock(20, 9, 2, 1, finPaint);
    drawBlock(20, 12, 5, 3, _darkInk);
    drawBlock(21, 13, 3, 1, finPaint);
    drawBlock(20, 16, 4, 3, _darkInk);
    drawBlock(21, 17, 2, 1, finPaint);

    drawBlock(8, 6, 9, 6, _darkInk);
    if (isCyber) {
      drawBlock(9, 5, 4, 2, _lightGray); // Mecha crest
      drawBlock(9, 7, 7, 4, _midGray);
    }
    // Eye
    drawBlock(10, 7, 2, 2, _highlight);

    // Arms & claws
    drawBlock(8, 13, 4, 3, _darkInk);
    drawBlock(7, 15, 2, 2, _darkInk);

    // Action-specific foreground animations
    if (actionState == 'eating') {
      // Open jaw devouring a compressed ball of human people (with stipple particles)
      drawBlock(7, 10, 5, 2, _darkInk);
      final chomp = (frame % 2 == 0) ? 0.0 : 1.0;
      drawBlock(3 + chomp, 10, 4, 4, _midGray);
      drawBlock(4 + chomp, 11, 2, 2, _darkInk);
      // Stipple crumbs
      drawBlock(2, 14 + chomp, 1, 1, _darkInk);
      drawBlock(5, 15, 1, 1, _midGray);
    } else if (actionState == 'playing') {
      drawBlock(7, 10, 5, 2, _darkInk);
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
