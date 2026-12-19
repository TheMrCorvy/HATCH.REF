import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../state/kaiju_state_notifier.dart';
import 'room_clock.dart';

// Keep one listener across tabs, including when the active room is offscreen.
final roomLifecycleProvider = Provider.autoDispose<void>((ref) {
  final listener = AppLifecycleListener(
    onResume: () {
      ref.invalidate(roomClockProvider);
      ref.read(gameStateProvider.notifier).resumeSleepRecovery();
    },
  );
  ref.onDispose(listener.dispose);
});
