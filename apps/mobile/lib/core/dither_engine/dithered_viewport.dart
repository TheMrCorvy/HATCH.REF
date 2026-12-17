import 'dart:ui' as ui;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../sprite_engine/kaiju_definition.dart';
import '../theme/app_palette.dart';
import 'kaiju_game.dart';

/// Composites the low-res Flame [KaijuGame] through `assets/shaders/bayer_dither.frag`
/// using off-screen render-to-texture (`setImageSampler(0, image)`) and nearest-neighbor
/// upscaling (`FilterQuality.none`).
class DitheredViewport extends StatefulWidget {
  final KaijuDefinition kaijuDef;
  final String action;
  final double luminanceBias;

  const DitheredViewport({
    super.key,
    required this.kaijuDef,
    required this.action,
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
      // Graceful fallback in headless test environments where shader compilation isn't active
    }
  }

  @override
  void didUpdateWidget(covariant DitheredViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    final palette = AppPalette.of(context);
    _game.updateState(
      kaijuDef: widget.kaijuDef,
      action: widget.action,
      backgroundColor: palette.background,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    _game.updateState(
      kaijuDef: widget.kaijuDef,
      action: widget.action,
      backgroundColor: palette.background,
    );

    final gameWidget = RepaintBoundary(
      child: GameWidget(game: _game),
    );

    if (_program == null) {
      return Container(
        color: palette.background,
        child: gameWidget,
      );
    }

    return _BayerDitherShaderFilter(
      program: _program!,
      lightColor: palette.background,
      darkColor: palette.foreground,
      luminanceBias: widget.luminanceBias,
      child: gameWidget,
    );
  }
}

class _BayerDitherShaderFilter extends SingleChildRenderObjectWidget {
  final ui.FragmentProgram program;
  final Color lightColor;
  final Color darkColor;
  final double luminanceBias;

  const _BayerDitherShaderFilter({
    required this.program,
    required this.lightColor,
    required this.darkColor,
    required this.luminanceBias,
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return DitherShaderRenderObject(
      program: program,
      lightColor: lightColor,
      darkColor: darkColor,
      luminanceBias: luminanceBias,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant DitherShaderRenderObject renderObject,
  ) {
    renderObject
      ..program = program
      ..lightColor = lightColor
      ..darkColor = darkColor
      ..luminanceBias = luminanceBias;
  }
}

class DitherShaderRenderObject extends RenderProxyBox {
  ui.FragmentProgram _program;
  Color _lightColor;
  Color _darkColor;
  double _luminanceBias;

  DitherShaderRenderObject({
    required ui.FragmentProgram program,
    required Color lightColor,
    required Color darkColor,
    required double luminanceBias,
  })  : _program = program,
        _lightColor = lightColor,
        _darkColor = darkColor,
        _luminanceBias = luminanceBias;

  set program(ui.FragmentProgram value) {
    if (_program == value) return;
    _program = value;
    markNeedsPaint();
  }

  set lightColor(Color value) {
    if (_lightColor == value) return;
    _lightColor = value;
    markNeedsPaint();
  }

  set darkColor(Color value) {
    if (_darkColor == value) return;
    _darkColor = value;
    markNeedsPaint();
  }

  set luminanceBias(double value) {
    if (_luminanceBias == value) return;
    _luminanceBias = value;
    markNeedsPaint();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final currentChild = child;
    if (currentChild == null || size.isEmpty) return;

    try {
      // Paint child into an off-screen OffsetLayer and capture as ui.Image
      final recorder = ui.PictureRecorder();
      final offscreenCanvas = Canvas(recorder);
      final childContext = PaintingContext(OffsetLayer(), Offset.zero & size);
      super.paint(childContext, Offset.zero);
      final offsetLayer = currentChild.layer as OffsetLayer?;

      ui.Image image;
      if (offsetLayer != null) {
        image = offsetLayer.toImageSync(Offset.zero & size);
      } else {
        context.paintChild(currentChild, offset);
        offscreenCanvas.drawRect(
          Offset.zero & size,
          Paint()..color = _lightColor,
        );
        final pic = recorder.endRecording();
        image = pic.toImageSync(
          size.width.ceil().clamp(1, 2048),
          size.height.ceil().clamp(1, 2048),
        );
        pic.dispose();
      }

      final shader = _program.fragmentShader()
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, _lightColor.r)
        ..setFloat(3, _lightColor.g)
        ..setFloat(4, _lightColor.b)
        ..setFloat(5, 1.0)
        ..setFloat(6, _darkColor.r)
        ..setFloat(7, _darkColor.g)
        ..setFloat(8, _darkColor.b)
        ..setFloat(9, 1.0)
        ..setFloat(10, _luminanceBias)
        ..setImageSampler(0, image);

      final paint = Paint()
        ..shader = shader
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false;

      context.canvas.save();
      context.canvas.translate(offset.dx, offset.dy);
      context.canvas.drawRect(Offset.zero & size, paint);
      context.canvas.restore();

      image.dispose();
    } catch (_) {
      // Fallback if rasterization is unsupported in current test harness
      super.paint(context, offset);
    }
  }
}
