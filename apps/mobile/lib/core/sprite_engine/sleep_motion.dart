import 'dart:math' as math;
import '../../plugins/models/sleep_config.dart';

class SleepPose {
  final double x, y, stride, curl, approach;
  final bool right;
  const SleepPose({
    this.x = 0,
    this.y = 0,
    this.stride = 0,
    this.curl = 0,
    this.approach = 0,
    this.right = false,
  });
}

class SleepMotion {
  final SleepConfig config;
  double _seconds = 0;
  bool _sleeping = false;
  SleepPose? _risingFrom;

  SleepMotion(this.config);

  double get _entry => config.entry.inMilliseconds / 1000;
  double get _wake => config.wake.inMilliseconds / 1000;
  bool get waking => _risingFrom != null;
  bool get resting => _sleeping && _seconds >= _entry;

  void begin({Duration? remaining}) {
    _sleeping = true;
    _risingFrom = null;
    _seconds = 0;
    catchUp(remaining);
  }

  void catchUp(Duration? remaining) {
    if (!_sleeping || resting || remaining == null) return;
    final elapsed =
        _entry - remaining.inMicroseconds / Duration.microsecondsPerSecond;
    _seconds = elapsed.clamp(_seconds, _entry);
  }

  void wake() {
    if (!_sleeping) return;
    _risingFrom = pose;
    _sleeping = false;
    _seconds = 0;
  }

  void advance(double dt) {
    _seconds += dt;
    if (waking && _seconds >= _wake) _risingFrom = null;
  }

  double _ease(double t) => t * t * (3 - 2 * t);

  SleepPose get pose {
    final from = _risingFrom;
    if (from != null) {
      final weight = 1 - _ease(_seconds / _wake);
      return SleepPose(
        x: from.x * weight,
        y: from.y * weight,
        right: from.right && weight > 0.5,
        stride: from.stride * weight,
        curl: from.curl * weight,
        approach: from.approach * weight,
      );
    }
    if (!_sleeping) return const SleepPose();
    if (resting) return const SleepPose(approach: 1, curl: 1);
    final progress = _seconds / _entry;
    const walk = 0.68;
    if (progress >= walk) {
      return SleepPose(
        approach: 1,
        curl: _ease((progress - walk) / (1 - walk)),
      );
    }
    final angle = progress / walk * math.pi * 2;
    return SleepPose(
      approach: _ease(progress / walk),
      x: -42 * math.sin(angle),
      y: 6 * (math.cos(angle) - 1),
      right: math.cos(angle) < 0,
      stride: math.sin(angle * 5),
    );
  }
}
