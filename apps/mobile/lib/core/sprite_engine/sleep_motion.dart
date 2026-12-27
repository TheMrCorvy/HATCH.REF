import 'dart:math' as math;
import '../../plugins/models/sleep_config.dart';

class SleepPose {
  final double approach, curl;
  const SleepPose({this.approach = 0, this.curl = 0});

  // Six footfalls up the aisle. Lift over the foot of the bed, then settle.
  double get phase => approach * 6 * math.pi;
  double get x => 7 * math.sin(approach * math.pi);
  double get y =>
      -12 *
      math
          .pow(math.sin(math.pi * ((approach - .56) / .44).clamp(0, 1)), 2)
          .toDouble();
}

class SleepMotion {
  final SleepConfig config;
  double _seconds = 0;
  bool _sleeping = false;
  double? _risingFrom;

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
    _risingFrom = _entryProgress;
    _sleeping = false;
    _seconds = 0;
  }

  void catchUpWake(double elapsed) {
    if (waking && elapsed > _seconds) advance(elapsed - _seconds);
  }

  void advance(double dt) {
    _seconds += dt;
    if (waking && _seconds >= _wake) _risingFrom = null;
  }

  double _ease(double t) => t * t * (3 - 2 * t);

  double get _entryProgress => (_seconds / _entry).clamp(0, 1);

  SleepPose get pose {
    final from = _risingFrom;
    if (!_sleeping && from == null) return const SleepPose();
    // Retrace only the part already played if woken on the way to bed.
    final progress =
        from == null ? _entryProgress : from * (1 - _seconds / _wake);
    const walk = .62;
    return SleepPose(
      approach: _ease((progress / walk).clamp(0, 1)),
      curl: _ease(((progress - walk) / (1 - walk)).clamp(0, 1)),
    );
  }
}
