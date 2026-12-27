import '../models/decay_progress.dart';
import '../models/kaiju_state.dart';
import '../plugins/models/sleep_config.dart';
import 'sleep_recovery.dart';

/// Settle wall time identically on load, resume and live updates.
KaijuInstance computeElapsedOfflineState({
  required KaijuInstance kaiju,
  required DateTime currentTime,
  required bool isActive,
  SleepConfig sleep = const SleepConfig(),
}) {
  final rested = kaiju.recoverSleep(currentTime, sleep);
  final woke = kaiju.isSleeping && !rested.isSleeping;
  final elapsed = currentTime.difference(kaiju.lastInteractionTimestamp);
  final minutes = elapsed.isNegative ? 0 : elapsed.inMinutes;
  if (minutes == 0 && !woke) return rested;

  // An offline sleep can end long before the next update.
  final awakeMinutes = switch ((kaiju.isSleeping, woke)) {
    (false, _) => minutes,
    (true, false) => 0,
    (true, true) => currentTime
        .difference(kaiju.fullEnergyAt(sleep))
        .inMinutes
        .clamp(0, minutes),
  };
  final previous = kaiju.decayProgress;
  final hunger = DecayProgress.advance(
    previous.hunger,
    5,
    minutes,
    isActive: isActive,
  );
  final energy = DecayProgress.advance(
    kaiju.isSleeping ? 0 : previous.energy,
    4,
    awakeMinutes,
    isActive: isActive,
  );
  final joy = DecayProgress.advance(
    previous.happiness,
    6,
    minutes,
    isActive: isActive,
  );
  return rested.copyWith(
    hunger: rested.hunger - hunger.loss,
    energy: rested.energy - energy.loss,
    happiness: rested.happiness - joy.loss,
    decayProgress: DecayProgress(
      hunger: hunger.remainder,
      energy: energy.remainder,
      happiness: joy.remainder,
    ),
    lastInteractionTimestamp:
        woke
            ? currentTime
            : kaiju.lastInteractionTimestamp.add(Duration(minutes: minutes)),
  );
}
