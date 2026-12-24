import 'dart:io';
import 'package:flutter/scheduler.dart';

int _ticks() {
  final stat = File('/proc/self/stat').readAsStringSync();
  // Fields 14 and 15, after the parenthesized process name in field 2.
  final fields = stat.substring(stat.lastIndexOf(')') + 2).split(' ');
  return int.parse(fields[11]) + int.parse(fields[12]);
}

Future<Map<String, Object?>> measure(int seconds) async {
  final frames = <FrameTiming>[];
  final binding = SchedulerBinding.instance;
  final hz = binding.platformDispatcher.views.first.display.refreshRate;
  final initial = ProcessInfo.currentRss;
  final ticks = _ticks();
  final timer = Stopwatch()..start();
  binding.addTimingsCallback(frames.addAll);
  try {
    await Future<void>.delayed(Duration(seconds: seconds));
  } finally {
    binding.removeTimingsCallback(frames.addAll);
    timer.stop();
  }
  final rss = ProcessInfo.currentRss;
  final elapsed = timer.elapsedMicroseconds / Duration.microsecondsPerSecond;
  final cpu = _ticks() - ticks;
  if (frames.isEmpty) {
    throw StateError('No frames measured. Open the animated room.');
  }
  double p95(Duration Function(FrameTiming) sample) {
    final times =
        frames.map((frame) => sample(frame).inMicroseconds).toList()..sort();
    return times[(times.length * 0.95).ceil() - 1] / 1000;
  }

  final budget = 1000000 / hz;
  return {
    'refreshHz': hz,
    'seconds': elapsed,
    'frames': frames.length,
    'fps': frames.length / elapsed,
    'overBudget':
        frames
            .where(
              (f) =>
                  f.buildDuration.inMicroseconds > budget ||
                  f.rasterDuration.inMicroseconds > budget,
            )
            .length,
    'p95BuildMs': p95((f) => f.buildDuration),
    'p95RasterMs': p95((f) => f.rasterDuration),
    'p95TotalMs': p95((f) => f.totalSpan),
    'rssBytes': rss,
    'rssChangeBytes': rss - initial,
    'cpuTicks': cpu,
  };
}
