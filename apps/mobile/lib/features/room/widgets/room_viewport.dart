import 'package:flutter/material.dart';
import '../../../core/dither_engine/dithered_viewport.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../logic/room_scene.dart';

class RoomViewport extends StatelessWidget {
  const RoomViewport({super.key, required this.scene});
  final RoomScene scene;

  @override
  Widget build(BuildContext context) {
    final (
      :type,
      :kaiju,
      :scenarioKey,
      :city,
      :elements,
      :lighting,
      :sleep,
      :remainingEntry,
      :doorCloseDurationMs,
      :transitionDurationMs,
      :elapsedTravel,
    ) = scene;
    return CameraReticleOverlay(
      background: ColoredBox(
        color: AppPalette.of(context).background,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: LayoutBuilder(
            builder:
                (_, bounds) => SizedBox(
                  width: bounds.biggest.shortestSide,
                  height: bounds.maxHeight,
                  child: DitheredViewport(
                    key: ValueKey((kaiju.id, city)),
                    kaijuDef: type,
                    elapsedTravel: elapsedTravel,
                    scenarioKey: scenarioKey,
                    city: city,
                    elements: elements,
                    action: kaiju.currentActionState,
                    actionRevision: kaiju.actionRevision,
                    doorCloseDurationMs: doorCloseDurationMs,
                    transitionDurationMs: transitionDurationMs,
                    lighting: lighting,
                    sleep: sleep,
                    remainingEntry: remainingEntry,
                  ),
                ),
          ),
        ),
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: ColoredBox(
          color: AppPalette.of(context).background,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Type: ${type.displayName}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ),
    );
  }
}
