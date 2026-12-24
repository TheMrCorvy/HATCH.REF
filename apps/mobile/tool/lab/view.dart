import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_bottom_nav.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_button.dart';

final surface = GlobalKey();

Map<String, Object?> inspectView() {
  final buttons = <String, Object?>{};
  String? tab;
  void visit(Element element) {
    final widget = element.widget;
    if (widget is RetroBottomNav) tab = widget.currentTab.label;
    if (widget is RetroButton && widget.onPressed != null) {
      final box = element.renderObject;
      if (box is RenderBox && box.hasSize) {
        final center = box.localToGlobal(box.size.center(Offset.zero));
        final point = center * View.of(element).devicePixelRatio;
        buttons[widget.label] = [point.dx.round(), point.dy.round()];
      }
    }
    element.visitChildren(visit);
  }

  surface.currentContext?.visitChildElements(visit);
  return {'tab': tab, 'buttons': buttons};
}

// Stop Flutter tickers at a repeatable frame during a visual fixture only.
class LabBinding extends WidgetsFlutterBinding {
  Duration? frozen;
  @override
  void handleBeginFrame(Duration? rawTimeStamp) {
    super.handleBeginFrame(frozen ?? rawTimeStamp);
  }
}

Future<void> capture(File file) async {
  final context = surface.currentContext!;
  final boundary = context.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(
    pixelRatio: View.of(context).devicePixelRatio,
  );
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await file.writeAsBytes(data!.buffer.asUint8List());
  } finally {
    image.dispose();
  }
}
