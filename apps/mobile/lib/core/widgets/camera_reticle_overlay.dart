import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

/// Decorative camera corner marks (`┌ ┐ └ ┘`) and optional HUD telemetry around viewports.
class CameraReticleOverlay extends StatelessWidget {
  final Widget child;
  final String? topLeftLine1;
  final String? topLeftLine2;
  final String? bottomRightLine1;
  final String? bottomRightLine2;

  const CameraReticleOverlay({
    super.key,
    required this.child,
    this.topLeftLine1,
    this.topLeftLine2,
    this.bottomRightLine1,
    this.bottomRightLine2,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final reticleStyle = TextStyle(
      fontFamily: 'VT323',
      fontSize: 22,
      height: 1.0,
      color: palette.foreground,
      fontWeight: FontWeight.bold,
    );
    final hudStyle = TextStyle(
      fontFamily: 'VT323',
      fontSize: 13,
      height: 1.1,
      color: palette.foreground.withValues(alpha: 0.75),
    );

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: palette.foreground, width: 1.5),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned(top: 2, left: 4, child: Text('┌', style: reticleStyle)),
          Positioned(top: 2, right: 4, child: Text('┐', style: reticleStyle)),
          Positioned(bottom: 2, left: 4, child: Text('└', style: reticleStyle)),
          Positioned(
              bottom: 2, right: 4, child: Text('┘', style: reticleStyle)),
          if (topLeftLine1 != null || topLeftLine2 != null)
            Positioned(
              top: 8,
              left: 16,
              child: IgnorePointer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (topLeftLine1 != null)
                      Text(topLeftLine1!, style: hudStyle),
                    if (topLeftLine2 != null)
                      Text(topLeftLine2!, style: hudStyle),
                  ],
                ),
              ),
            ),
          if (bottomRightLine1 != null || bottomRightLine2 != null)
            Positioned(
              bottom: 8,
              right: 16,
              child: IgnorePointer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (bottomRightLine1 != null)
                      Text(bottomRightLine1!, style: hudStyle),
                    if (bottomRightLine2 != null)
                      Text(bottomRightLine2!, style: hudStyle),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
