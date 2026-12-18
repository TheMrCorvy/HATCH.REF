import '../models/kaiju_state.dart';

KaijuInstance computeElapsedOfflineState({
  required KaijuInstance kaiju,
  required DateTime currentTime,
  required bool isActive,
}) {
  final elapsedMinutes =
      currentTime.difference(kaiju.lastInteractionTimestamp).inMinutes;
  final elapsedHours = elapsedMinutes / 60.0;

  if (elapsedHours < 0.02) {
    return kaiju;
  }

  final multiplier = isActive ? 1.0 : 0.1;

  final hungerDecay = (5.0 * elapsedHours * multiplier).round();
  final energyDecay = (4.0 * elapsedHours * multiplier).round();
  final happinessDecay = (6.0 * elapsedHours * multiplier).round();

  return kaiju.copyWith(
    hunger: kaiju.hunger - hungerDecay,
    energy: kaiju.energy - energyDecay,
    happiness: kaiju.happiness - happinessDecay,
    lastInteractionTimestamp: currentTime,
  );
}
