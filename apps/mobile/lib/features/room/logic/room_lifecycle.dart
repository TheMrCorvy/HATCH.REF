import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../state/kaiju_state_notifier.dart';
import 'room_clock.dart';

// Keep one listener across tabs, including when the active room is offscreen.
final roomLifecycleProvider = Provider.autoDispose<void>((ref) {
  void refresh() => ref.read(gameStateProvider.notifier).refreshStats();
  final timer = Timer.periodic(const Duration(minutes: 1), (_) => refresh());
  ref.onDispose(timer.cancel);
  final listener = AppLifecycleListener(
    onResume: () {
      ref.invalidate(roomClockProvider);
      refresh();
    },
  );
  ref.onDispose(listener.dispose);
});
