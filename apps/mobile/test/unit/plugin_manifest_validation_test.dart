import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/age_phase.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';

void main() {
  final registry = PluginRegistry();
  for (final invalid in [
    '{"actions":[{"id":"bad","action_type":"UNKNOWN"}]}',
    '{"customizations":[{"id":"bad","category":"UNKNOWN"}]}',
  ]) {
    test(
        'rejects unsupported entries without replacing active actions: $invalid',
        () async {
      await registry.loadBundledPocManifest('{"actions":[{"id":"eat"}]}');
      await expectLater(
          registry.loadBundledPocManifest(invalid), throwsFormatException);
      final actions =
          registry.getEnabledUserActions(kaijuPhase: AgePhase.child);
      expect(actions.single.id, 'eat');
    });
  }
}
