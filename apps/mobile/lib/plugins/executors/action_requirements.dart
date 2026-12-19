import '../../models/kaiju_state.dart';
import '../models/action_plugin_config.dart';
import '../models/manifest_fields.dart';

extension ActionRequirements on ActionPluginConfig {
  String get animation =>
      parameters.optional<String>('animation_sequence') ?? 'idle';
  int get minimumEnergy => parameters.integer('min_energy');
  String? get recoveryStat => parameters.optional<String>('recovery_stat');

  String? blockReason(
    KaijuInstance kaiju,
    Iterable<ActionPluginConfig> actions,
  ) {
    final flag = activeBlocker(kaiju);
    if (flag != null) {
      return '> [ALERT] {nickname} cannot perform $displayName ($flag).';
    }
    if (kaiju.isSleeping && animation == 'sleeping') {
      return '{nickname} is already asleep.';
    }
    if (!hasEnoughEnergy(kaiju)) {
      return parameters.optional<String>('low_energy_message') ??
          '> [ALERT] {nickname} is too exhausted to ${displayName.toLowerCase()}! Needs dormancy.';
    }

    final empty = {
      if (kaiju.hunger == 0) 'hunger': 'Fullness',
      if (kaiju.energy == 0) 'energy': 'Energy',
      if (kaiju.happiness == 0) 'happiness': 'Joy',
    };
    if (empty.isEmpty) return null;

    final stat = recoveryStat;
    final needsEnergy =
        kaiju.happiness == 0 && kaiju.energy < actions.joyEnergyMinimum;
    if ((empty.containsKey(stat) || (stat == 'energy' && needsEnergy)) &&
        (parameters.integer('${stat}_delta') > 0 ||
            (stat == 'energy' && animation == 'sleeping'))) {
      return null;
    }
    return 'Restore ${empty.values.join(' or ')} first.';
  }

  String? activeBlocker(KaijuInstance kaiju) {
    for (final flag in blockingConditions) {
      if (kaiju.statusFlags[flag] == true) return flag;
    }
    return null;
  }

  bool hasEnoughEnergy(KaijuInstance kaiju) => kaiju.energy >= minimumEnergy;
}

extension CareRequirements on Iterable<ActionPluginConfig> {
  int get joyEnergyMinimum =>
      where(
        (a) => a.recoveryStat == 'happiness',
      ).map((a) => a.minimumEnergy).firstOrNull ??
      0;
}
