import '../models/identifiers.dart';
import 'dart:async';
import '../models/kaiju_state.dart';
import '../plugins/models/sleep_config.dart';
import 'sleep_recovery.dart';

class ActionTimers {
  final SleepConfig sleep;
  final DateTime Function() now;
  final void Function(KaijuId id) onDue;
  final _timers = <KaijuId, ({Timer timer, Duration? resetAfter})>{};

  ActionTimers(this.sleep, this.now, this.onDue);

  Duration? transientDuration(KaijuId id) => _timers[id]?.resetAfter;

  void cancel(KaijuId id) => _timers.remove(id)?.timer.cancel();

  void schedule(KaijuInstance kaiju, {Duration? resetAfter}) {
    cancel(kaiju.id);
    final delay =
        kaiju.isSleeping ? kaiju.nextRecovery(now(), sleep) : resetAfter;
    if (delay == null) return;
    final timer = Timer(delay, () {
      _timers.remove(kaiju.id);
      onDue(kaiju.id);
    });
    _timers[kaiju.id] = (timer: timer, resetAfter: resetAfter);
  }

  void dispose() {
    for (final entry in _timers.values) {
      entry.timer.cancel();
    }
    _timers.clear();
  }
}
