import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/core/widgets/retro_bottom_nav.dart';
import 'profile.dart';
import 'session.dart';
import 'view.dart';

Future<void> main() async {
  if (!kDebugMode) throw UnsupportedError('Only available in debug builds.');
  final binding = LabBinding();
  final lab = Lab(await PluginRegistry().loadBundledManifest());
  void report(Object error) {
    if (lab.errors.length >= 20) lab.errors.removeAt(0);
    lab.errors.add(error.toString());
  }

  FlutterError.onError = (details) {
    report(details.exception);
    FlutterError.presentError(details);
  };
  binding.platformDispatcher.onError = (error, stack) {
    report(error);
    return false;
  };
  await lab.load('room');
  await listen(lab, binding);
}

// ADB run-as and this process can access the same private files. Only
// dispatch complete requests addressed to this process, one at a time.
Future<void> listen(Lab lab, LabBinding binding) async {
  final cache = Directory(
    '/data/data/com.unixtamagotchi.tamagotchi_mobile.lab/cache',
  );
  final pattern = RegExp('^lab-$pid-[0-9a-f-]+[.]in\$');
  while (true) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await for (final request in cache
        .list(followLinks: false)
        .where((f) => pattern.hasMatch(f.uri.pathSegments.last))) {
      final base = request.path.substring(0, request.path.length - 3);
      Json result;
      try {
        final data = await File(request.path).readAsString();
        final args =
            jsonDecode(utf8.decode(base64.decode(data.trim()))) as Json;
        final op = args['op']! as String;
        final needsFrame =
            const {
              'scenario',
              'reset',
              'stats',
              'credits',
              'capture',
              'profile',
            }.contains(op) ||
            (op == 'advance' && args['resume'] != true);
        if (needsFrame && binding.lifecycleState != AppLifecycleState.resumed) {
          throw StateError('Bring the lab to the foreground first.');
        }
        result = switch (op) {
          'capture' => await visual(lab, binding, args, File('$base.png')),
          'profile' => await measure(args['seconds']! as int),
          _ => await lab.command(op, args),
        };
      } catch (error) {
        result = {'error': error.toString()};
      }
      // An interrupted host may already have withdrawn a timed-out request.
      if (!await request.exists()) continue;
      try {
        await request.delete();
      } on PathNotFoundException {
        continue;
      }
      final file = await File('$base.tmp').writeAsString(jsonEncode(result));
      await file.rename('$base.out');
    }
  }
}

Future<Json> visual(Lab lab, LabBinding binding, Json args, File file) async {
  final scene = args['scene'];
  binding.frozen = binding.currentSystemFrameTimeStamp;
  try {
    await lab.load(
      switch (scene) {
        'shop' => 'fresh',
        'sleep' => 'sleeping-kaiju',
        'city' => 'city',
        'swap' => 'roster',
        _ => 'room',
      },
      palette: args['palette'] as String?,
      night: scene == 'night',
    );
    if (scene == 'swap' || scene == 'conf') {
      void open(Element node) {
        final widget = node.widget;
        if (widget is RetroBottomNav) {
          widget.onTabChanged(scene == 'swap' ? AppTab.swap : AppTab.settings);
          return;
        }
        node.visitChildren(open);
      }

      surface.currentContext!.visitChildElements(open);
    }
    await Future<void>.delayed(const Duration(milliseconds: 600));
    binding.frozen = binding.frozen! + const Duration(milliseconds: 400);
    await binding.endOfFrame.timeout(const Duration(seconds: 3));
    await capture(file);
    return {
      'palette': lab.settings.activePaletteId.value,
      'errors': lab.errors,
    };
  } finally {
    binding.frozen = null;
    binding.resetEpoch();
  }
}
