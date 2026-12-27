import '../models/kaiju_state.dart';
import '../plugins/models/sleep_config.dart';

extension SleepRecovery on KaijuInstance {
  DateTime _checkpoint(SleepConfig config) =>
      sleepCheckpoint ?? lastInteractionTimestamp.add(config.entry);

  DateTime fullEnergyAt(SleepConfig config) {
    final missing = 100 - energy.clamp(1, 100);
    final ticks = (missing + config.gain - 1) ~/ config.gain;
    return _checkpoint(config).add(config.interval * ticks);
  }

  KaijuInstance recoverSleep(DateTime now, SleepConfig config) {
    if (!isSleeping) return this;
    if (energy == 100 || !now.isBefore(fullEnergyAt(config))) {
      return copyWith(energy: 100, currentActionState: 'idle');
    }
    final checkpoint = _checkpoint(config);
    final elapsed = now.difference(checkpoint);
    final count =
        elapsed.isNegative
            ? 0
            : elapsed.inMicroseconds ~/ config.interval.inMicroseconds;
    if (count == 0 && energy > 0 && sleepCheckpoint != null) return this;
    return copyWith(
      energy: energy.clamp(1, 100) + count * config.gain,
      sleepCheckpoint: checkpoint.add(config.interval * count),
    );
  }

  Duration? nextRecovery(DateTime now, SleepConfig config) {
    if (!isSleeping || energy >= 100) return null;
    return sleepCheckpoint!.add(config.interval).difference(now);
  }
}
