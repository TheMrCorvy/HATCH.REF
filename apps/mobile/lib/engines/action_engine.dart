import '../const/api_routes.dart';
import '../models/kaiju_state.dart';
import '../models/identifiers.dart';
import '../models/care_outcome.dart';
import '../plugins/models/plugin_snapshot.dart';
import '../plugins/models/user_action.dart';
import '../plugins/executors/action_requirements.dart';
import 'scenario_engine.dart';

sealed class CareDecision {
  const CareDecision();
}

sealed class AcceptedCare extends CareDecision {
  final UserAction action;
  const AcceptedCare(this.action);
}

final class ReadyHere extends AcceptedCare {
  const ReadyHere(super.action);
}

final class TravelTo extends AcceptedCare {
  final ScenarioKey destination;
  const TravelTo(super.action, this.destination);
}

final class Blocked extends CareDecision {
  final CareBlock cause;
  final String message;
  const Blocked(this.cause, this.message);
}

Iterable<PublishedAction> visibleActions(
  KaijuInstance target,
  PluginSnapshot snapshot,
) => snapshot.actions.values.where(
  (entry) =>
      entry.action.eligible(target.agePhase) &&
      (entry.owner == target.activeScenarioId ||
          entry.metadata.has(
            ActionRestriction.pluginsShouldKnowPublicActionInfo,
          )),
);

CareDecision resolveCare({
  required KaijuInstance target,
  required ActionKey key,
  required PluginSnapshot snapshot,
}) {
  if (TravelPose.values.any((p) => p.wire == target.currentActionState)) {
    return const Blocked(CareBlock.traveling, 'Already traveling.');
  }
  final visible = visibleActions(target, snapshot);
  final entry = visible.where((e) => e.action.key == key).firstOrNull;
  if (entry == null) {
    return const Blocked(CareBlock.unavailable, 'Action unavailable.');
  }
  final reason = blockReason(
    target,
    entry.action,
    visible.map((e) => e.action),
  );
  if (reason != null) return Blocked(reason.cause, reason.message);
  if (entry.metadata.has(ActionRestriction.onlyFromAssociatedScenario) &&
      target.activeScenarioId != entry.owner) {
    return TravelTo(entry.action, entry.owner);
  }
  return ReadyHere(entry.action);
}
