import 'saved_fields.dart';

/// Fractional losses in 1/600 points. One hour has 60 minutes, and standby
/// runs at a tenth of the active rate. Carry the rounding error to the next
/// update so one hour gives the same loss as 60 one-minute checks.
class DecayProgress {
  final int hunger;
  final int energy;
  final int happiness;
  const DecayProgress({this.hunger = 0, this.energy = 0, this.happiness = 0});

  static const _unit = 600;
  static const _half = _unit ~/ 2;

  static ({int loss, int remainder}) advance(
    int remainder,
    int hourlyRate,
    int minutes, {
    required bool isActive,
  }) {
    final total = remainder + hourlyRate * minutes * (isActive ? 10 : 1);
    final loss = (total + _half) ~/ _unit;
    return (loss: loss, remainder: total - loss * _unit);
  }

  bool get isEmpty => hunger == 0 && energy == 0 && happiness == 0;

  Map<String, int> toJson() => {
    'hunger': hunger,
    'energy': energy,
    'happiness': happiness,
  };

  factory DecayProgress.fromJson(Object? data) {
    if (data is! Map<String, Object?>) return const DecayProgress();
    int read(String key) {
      final value = data.integer(key) ?? 0;
      return value >= -_half && value < _half ? value : 0;
    }

    return DecayProgress(
      hunger: read('hunger'),
      energy: read('energy'),
      happiness: read('happiness'),
    );
  }
}
