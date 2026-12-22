import '../models/identifiers.dart';
import 'dart:async';
import '../models/kaiju_state.dart';
import '../plugins/models/sleep_config.dart';
import 'sleep_recovery.dart';

class ActionTimers {
  final SleepConfig sleep;
  final DateTime Function() now;
  final void Function(KaijuId id) onDue;
  final _timers = <KaijuId, Timer>{};

  ActionTimers(this.sleep, this.now, this.onDue);

  void schedule(KaijuInstance kaiju, {Duration? resetAfter}) {
    _timers.remove(kaiju.id)?.cancel();
    final delay =
        kaiju.isSleeping ? kaiju.nextRecovery(now(), sleep) : resetAfter;
    if (delay == null) return;
    _timers[kaiju.id] = Timer(delay, () {
      _timers.remove(kaiju.id);
      onDue(kaiju.id);
    });
  }

  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
  }
}
