import 'manifest_fields.dart';

class SleepConfig {
  final Duration entry;
  final Duration wake;
  final Duration interval;
  final int gain;

  const SleepConfig({
    this.entry = const Duration(milliseconds: 3200),
    this.wake = const Duration(milliseconds: 1800),
    this.interval = const Duration(seconds: 5),
    this.gain = 5,
  });

  factory SleepConfig.fromParameters(Map<String, Object?> params) {
    const defaults = SleepConfig();
    Duration duration(String key, Duration fallback) {
      final ms = params.integer(key);
      return ms > 0 ? Duration(milliseconds: ms) : fallback;
    }

    final gain = params.integer('energy_per_interval');
    return SleepConfig(
      entry: duration('duration_ms', defaults.entry),
      wake: duration('wake_duration_ms', defaults.wake),
      interval: duration('recovery_interval_ms', defaults.interval),
      gain: gain > 0 ? gain : defaults.gain,
    );
  }
}
