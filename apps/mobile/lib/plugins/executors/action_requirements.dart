import '../../models/kaiju_state.dart';
import '../models/action_plugin_config.dart';
import '../models/manifest_fields.dart';

extension ActionRequirements on ActionPluginConfig {
  String? activeBlocker(KaijuInstance kaiju) {
    for (final flag in blockingConditions) {
      if (kaiju.statusFlags[flag] == true) return flag;
    }
    return null;
  }

  bool hasEnoughEnergy(KaijuInstance kaiju) =>
      kaiju.energy >= parameters.integer('min_energy');
}
