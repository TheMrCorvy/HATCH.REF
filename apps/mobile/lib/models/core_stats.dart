enum CoreStat { hunger, energy, happiness }

typedef StatDelta = ({int hunger, int energy, int happiness});
typedef StatChange = ({CoreStats after, StatDelta actual});

final class CoreStats {
  final int hunger;
  final int energy;
  final int happiness;
  CoreStats({required int hunger, required int energy, required int happiness})
    : hunger = hunger.clamp(0, 100),
      energy = energy.clamp(0, 100),
      happiness = happiness.clamp(0, 100);

  StatChange apply(StatDelta delta) {
    final after = CoreStats(
      hunger: hunger + delta.hunger,
      energy: energy + delta.energy,
      happiness: happiness + delta.happiness,
    );
    return (
      after: after,
      actual: (
        hunger: after.hunger - hunger,
        energy: after.energy - energy,
        happiness: after.happiness - happiness,
      ),
    );
  }
}
