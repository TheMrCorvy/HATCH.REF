import 'dart:async';
import '../models/identifiers.dart';
import '../plugins/models/travel_timing.dart';

enum TravelPose {
  waking('waking'),
  walkingOut('walking_out'),
  fadeOut('fade_to_black'),
  fadeIn('fade_from_black'),
  closingDoor('closing_door');

  const TravelPose(this.wire);
  final String wire;
}

typedef TravelProgress =
    ({Duration duration, Duration elapsed, Duration? entryAtWake});

typedef PresentPose = void Function(TravelPose, ScenarioKey?);

/// Each trip owns its timer. Closing a screen never cancels a trip.
class ScenarioEngine {
  final _pending = <KaijuId, _Trip>{};
  final DateTime Function() _now;
  ScenarioEngine(this._now);

  TravelProgress? progressFor(KaijuId id) {
    final trip = _pending[id];
    if (trip == null) return null;
    final delta = _now().difference(trip.started).inMicroseconds;
    final duration = trip.duration;
    return (
      duration: duration,
      entryAtWake: trip.entryAtWake,
      elapsed: Duration(microseconds: delta.clamp(0, duration.inMicroseconds)),
    );
  }

  Future<bool> transition({
    required KaijuId id,
    required ScenarioKey destination,
    required TravelTiming timing,
    required Duration wake,
    Duration? entryAtWake,
    required PresentPose present,
  }) async {
    if (_pending.containsKey(id)) return false;
    final trip = _Trip();
    _pending[id] = trip;
    try {
      for (final (pose, duration, scene) in [
        if (wake > Duration.zero) (TravelPose.waking, wake, null),
        (TravelPose.walkingOut, timing.exit, null),
        (TravelPose.fadeOut, timing.fade, null),
        (TravelPose.fadeIn, timing.fade, destination),
        if (destination == const ScenarioKey('main_room'))
          (TravelPose.closingDoor, timing.door, destination),
      ]) {
        trip.entryAtWake = pose == TravelPose.waking ? entryAtWake : null;
        trip.started = _now();
        trip.duration = duration;
        final finished = trip.wait(duration);
        present(pose, scene);
        if (!await finished || _pending[id] != trip) return false;
      }
      return true;
    } finally {
      _pending.remove(id);
      trip.cancel();
    }
  }

  void dispose() {
    for (final trip in _pending.values) {
      trip.cancel();
    }
    _pending.clear();
  }
}

class _Trip {
  late DateTime started;
  late Duration duration;
  Duration? entryAtWake;
  Timer? timer;
  Completer<bool>? _step;

  Future<bool> wait(Duration delay) {
    final step = Completer<bool>();
    _step = step;
    timer = Timer(delay, () => step.complete(true));
    return step.future;
  }

  void cancel() {
    timer?.cancel();
    final step = _step;
    if (step != null && !step.isCompleted) step.complete(false);
  }
}
