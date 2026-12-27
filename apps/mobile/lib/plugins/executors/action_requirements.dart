import '../../models/kaiju_state.dart';
import '../../models/care_outcome.dart';
import '../../models/core_stats.dart';
import '../models/user_action.dart';
import '../models/action_plugin_config.dart';
import '../models/manifest_fields.dart';

typedef Denial = ({CareBlock cause, String message});

Denial? blockReason(
  KaijuInstance k,
  UserAction action,
  Iterable<UserAction> eligible,
) {
  Denial deny(CareBlock cause, String text) => (
    cause: cause,
    message: text.replaceAll('{nickname}', k.nickname),
  );
  for (final flag in action.blockers) {
    if (k.statusFlags[flag] == true) {
      return deny(
        CareBlock.status,
        '> [ALERT] {nickname} cannot perform ${action.displayName} ($flag).',
      );
    }
  }
  if (k.isSleeping && action.sleep != null) {
    return deny(CareBlock.alreadyAsleep, '{nickname} is already asleep.');
  }
  final role = action.recoveryStat;
  final full = switch (role) {
    CoreStat.hunger when k.hunger == 100 => 'Fullness',
    CoreStat.energy when k.energy == 100 => 'Energy',
    CoreStat.happiness when k.happiness == 100 => 'Joy',
    _ => null,
  };
  if (full != null) {
    return deny(CareBlock.fullMeter, '$full is already at 100%.');
  }
  if (k.energy < action.minimumEnergy) {
    return deny(
      CareBlock.lowEnergy,
      action.lowEnergyMessage ??
          '> [ALERT] {nickname} is too exhausted to ${action.displayName.toLowerCase()}! Needs dormancy.',
    );
  }
  final empty = {
    if (k.hunger == 0) CoreStat.hunger: 'Fullness',
    if (k.energy == 0) CoreStat.energy: 'Energy',
    if (k.happiness == 0) CoreStat.happiness: 'Joy',
  };
  if (empty.isEmpty) return null;
  final restores = switch (role) {
    CoreStat.hunger => action.delta.hunger > 0,
    CoreStat.energy => action.sleep != null || action.delta.energy > 0,
    CoreStat.happiness => action.delta.happiness > 0,
    null => false,
  };
  final joyMinimum =
      eligible
          .where((a) => a.recoveryStat == CoreStat.happiness)
          .firstOrNull
          ?.minimumEnergy ??
      0;
  final needsEnergy =
      role == CoreStat.energy && k.happiness == 0 && k.energy < joyMinimum;
  if (restores && (empty.containsKey(role) || needsEnergy)) return null;
  return deny(
    CareBlock.emptyMeter,
    'Restore ${empty.values.join(' or ')} first.',
  );
}

// Shared prerequisites for future autonomous previews.
extension AutonomousRequirements on ActionPluginConfig {
  int get minimumEnergy => parameters.integer('min_energy');
  String? activeBlocker(KaijuInstance kaiju) {
    for (final flag in blockingConditions) {
      if (kaiju.statusFlags[flag] == true) return flag;
    }
    return null;
  }

  bool hasEnoughEnergy(KaijuInstance kaiju) => kaiju.energy >= minimumEnergy;
}
