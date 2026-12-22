import '../../models/core_stats.dart';
import '../../models/kaiju_state.dart';
import '../models/sleep_config.dart';
import '../models/user_action.dart';

sealed class Presentation {
  const Presentation();
}

final class Transient extends Presentation {
  final String animation;
  final Duration duration;
  const Transient(this.animation, this.duration);
}

final class Sleeping extends Presentation {
  final SleepConfig config;
  const Sleeping(this.config);
}

typedef CareEffect =
    ({StatDelta requested, String messageTemplate, Presentation presentation});

class GenericUserActionExecutor {
  static CareEffect execute({
    required KaijuInstance target,
    required UserAction action,
  }) {
    final sleep = action.sleep;
    return (
      messageTemplate: action.successMessage,
      requested: (
        hunger: action.delta.hunger,
        energy:
            sleep == null ? action.delta.energy : (target.energy == 0 ? 1 : 0),
        happiness: action.delta.happiness,
      ),
      presentation:
          sleep == null
              ? Transient(action.animation, action.duration)
              : Sleeping(sleep),
    );
  }
}
