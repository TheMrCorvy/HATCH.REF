import 'dart:ui' as ui;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../sprite_engine/kaiju_definition.dart';
import '../theme/app_palette.dart';
import 'kaiju_game.dart';

part 'dither_shader_filter.dart';

/// Composites the low-res Flame [KaijuGame] through `assets/shaders/bayer_dither.frag`
/// using off-screen render-to-texture (`setImageSampler(0, image)`) and nearest-neighbor
/// upscaling (`FilterQuality.none`).
class DitheredViewport extends StatefulWidget {
  final KaijuDefinition kaijuDef;
  final String action;
  final int actionRevision;
  final double luminanceBias;

  const DitheredViewport({
    super.key,
    required this.kaijuDef,
    required this.action,
    required this.actionRevision,
    this.luminanceBias = 0.0,
  });

  @override
  State<DitheredViewport> createState() => _DitheredViewportState();
}

class _DitheredViewportState extends State<DitheredViewport> {
  late final KaijuGame _game;
  ui.FragmentProgram? _program;

  @override
  void initState() {
    super.initState();
    _game = KaijuGame(
      kaijuDef: widget.kaijuDef,
      currentAction: widget.action,
      actionRevision: widget.actionRevision,
    );
    _loadShader();
  }

  Future<void> _loadShader() async {
    try {
      final program = await ui.FragmentProgram.fromAsset(
          'assets/shaders/bayer_dither.frag');
      if (mounted) {
        setState(() {
          _program = program;
        });
      }
    } catch (_) {
      // Continue painting the scene directly.
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    _game.updateState(
      kaijuDef: widget.kaijuDef,
      action: widget.action,
      actionRevision: widget.actionRevision,
      backgroundColor: palette.background,
    );

    return _BayerDitherShaderFilter(
      program: _program,
      lightColor: palette.background,
      darkColor: palette.foreground,
      luminanceBias: widget.luminanceBias,
      child: GameWidget(game: _game, addRepaintBoundary: false),
    );
  }
}
