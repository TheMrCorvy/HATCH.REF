part of 'dithered_viewport.dart';

class _BayerDitherShaderFilter extends SingleChildRenderObjectWidget {
  final ui.FragmentProgram? program;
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
  ui.FragmentProgram? _program;
  Color _lightColor;
  Color _darkColor;
  double _luminanceBias;

  DitherShaderRenderObject({
    required ui.FragmentProgram? program,
    required Color lightColor,
    required Color darkColor,
    required double luminanceBias,
  }) : _program = program,
       _lightColor = lightColor,
       _darkColor = darkColor,
       _luminanceBias = luminanceBias;

  set program(ui.FragmentProgram? value) {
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

    final program = _program;
    if (program == null) {
      super.paint(context, offset);
      return;
    }
    ui.Image? image;
    ui.FragmentShader? shader;
    try {
      image = _captureScene();
      shader = program.fragmentShader();
      shader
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

      final paint =
          Paint()
            ..shader = shader
            ..filterQuality = FilterQuality.none
            ..isAntiAlias = false;

      final canvas = context.canvas;
      canvas.save();
      try {
        canvas.translate(offset.dx, offset.dy);
        canvas.drawRect(Offset.zero & size, paint);
      } finally {
        canvas.restore();
      }
    } catch (_) {
      super.paint(context, offset);
    } finally {
      shader?.dispose();
      image?.dispose();
    }
  }

  ui.Image _captureScene() {
    final bounds = Offset.zero & size;
    final layer = OffsetLayer();
    final handle = LayerHandle<OffsetLayer>(layer);
    try {
      final recording = _SceneRecording(layer, bounds);
      super.paint(recording, Offset.zero);
      return recording.capture();
    } finally {
      handle.layer = null;
    }
  }
}

class _SceneRecording extends PaintingContext {
  final OffsetLayer scene;
  final Rect bounds;

  _SceneRecording(this.scene, this.bounds) : super(scene, bounds);

  ui.Image capture() {
    stopRecordingIfNeeded();
    return scene.toImageSync(bounds);
  }
}
