import 'dart:async';
import 'dart:ui' as ui;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../sprite_engine/kaiju_definition.dart';
import '../sprite_engine/room_lighting.dart';
import '../sprite_engine/upper_sky.dart';
import '../../plugins/scene_element.dart';
import '../../plugins/city/city_frame.dart';
import '../../plugins/models/sleep_config.dart';
import '../theme/app_palette.dart';
import 'kaiju_game.dart';

part 'dither_shader_filter.dart';

/// Composites the low-res Flame [KaijuGame] through `assets/shaders/bayer_dither.frag`
/// using off-screen render-to-texture (`setImageSampler(0, image)`) and nearest-neighbor
/// upscaling (`FilterQuality.none`).
class DitheredViewport extends StatefulWidget {
  final KaijuDefinition kaijuDef;
  final String action;
  final String scenarioKey;
  final CityTimeline? city;
  final List<SceneElement>? elements;
  final int actionRevision;
  final int doorCloseDurationMs;
  final int transitionDurationMs;
  final RoomLighting lighting;
  final SleepConfig sleep;
  final Duration? remainingEntry;
  final Duration elapsedTravel;

  const DitheredViewport({
    super.key,
    required this.kaijuDef,
    required this.action,
    this.scenarioKey = 'main_room',
    this.city,
    required this.actionRevision,
    this.elements,
    this.doorCloseDurationMs = 1200,
    this.transitionDurationMs = 300,
    this.lighting = const RoomLighting.noon(),
    this.sleep = const SleepConfig(),
    this.remainingEntry,
    this.elapsedTravel = Duration.zero,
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
      scenarioKey: widget.scenarioKey,
      city: widget.city,
      currentAction: widget.action,
      sleep: widget.sleep,
      actionRevision: widget.actionRevision,
    );
    unawaited(_loadShader());
  }

  Future<void> _loadShader() async {
    try {
      final program = await ui.FragmentProgram.fromAsset(
        'assets/shaders/bayer_dither.frag',
      );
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
      scenarioKey: widget.scenarioKey,
      elements: widget.elements,
      lighting: widget.lighting,
      remainingEntry: widget.remainingEntry,
      elapsedTravel: widget.elapsedTravel,
      actionRevision: widget.actionRevision,
      doorCloseDurationMs: widget.doorCloseDurationMs,
      transitionDurationMs: widget.transitionDurationMs,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        _BayerDitherShaderFilter(
          program: _program,
          lightColor: palette.background,
          darkColor: palette.foreground,
          luminanceBias: widget.lighting.bias,
          child: CustomPaint(
            painter: UpperSky(
              widget.lighting,
              showCelestials: widget.scenarioKey != 'city',
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AspectRatio(
                aspectRatio: 1,
                child: GameWidget(game: _game, addRepaintBoundary: false),
              ),
            ),
          ),
        ),
        if (widget.action == 'fade_to_black' ||
            widget.action == 'fade_from_black')
          _fade(),
      ],
    );
  }

  Widget _fade() {
    final darkening = widget.action == 'fade_to_black';
    final duration = Duration(milliseconds: widget.transitionDurationMs);
    final elapsed = widget.elapsedTravel;
    final progress = elapsed.inMicroseconds / duration.inMicroseconds;
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(widget.actionRevision),
        tween: Tween(
          begin: darkening ? progress : 1 - progress,
          end: darkening ? 1 : 0,
        ),
        duration: duration - elapsed,
        curve: Curves.easeInOut,
        builder: (_, value, child) => Opacity(opacity: value, child: child),
        child: const ColoredBox(color: Colors.black),
      ),
    );
  }
}
