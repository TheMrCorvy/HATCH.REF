import 'core_stats.dart';
import 'identifiers.dart';

enum CareBlock {
  unavailable,
  status,
  alreadyAsleep,
  lowEnergy,
  emptyMeter,
  fullMeter,
  traveling,
}

sealed class CareOutcome {
  const CareOutcome();
}

final class Applied extends CareOutcome {
  final KaijuId target;
  final StatDelta actual;
  final ScenarioKey destination;
  final String message;
  const Applied({
    required this.target,
    required this.actual,
    required this.destination,
    required this.message,
  });
}

final class Rejected extends CareOutcome {
  final CareBlock cause;
  final String message;
  const Rejected(this.cause, this.message);
}

final class NoCompanion extends CareOutcome {
  const NoCompanion();
}

enum SwitchResult { selected, notOwned }
