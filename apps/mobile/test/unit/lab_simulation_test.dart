import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import '../../tool/lab/fixtures.dart';
import '../../tool/lab/simulation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PluginSnapshot plugins;
  setUpAll(() async {
    plugins = await PluginRegistry().loadBundledManifest();
  });

  test('plans from Node decode without trailing Base64URL padding', () {
    for (final repeat in [1, 20, 300]) {
      final plan = {'repeat': repeat};
      final encoded = base64Url.encode(utf8.encode(jsonEncode(plan)));
      expect(decodePlan(encoded.replaceAll('=', '')), plan);
    }
  });

  test('replay preserves partial sleep and decays only awake energy', () {
    final config = {
      'scenario': 'room',
      'steps': ['sleep', '8', '1', '28791', 'eat', 'play'],
      'repeat': 1,
    };
    final rows = simulate(plugins, config);
    expect(rows, simulate(plugins, config));
    expect(rows.map((r) => r['energy']), [80, 80, 80, 85, 68, 63, 43]);
    expect(rows[4]['sleeping'], isFalse);
    expect(rows.last['scene'], 'city');
    expect(rows.last['hunger'], 40);
    expect(rows.last['happiness'], 67);
    expect(rows.last['credits'], 240);
  });

  test(
    'repeat spends real catalog prices and blocks unaffordable purchases',
    () {
      final rows = simulate(plugins, {
        'scenario': 'fresh',
        'steps': ['buy:item_pipscale'],
        'repeat': 3,
      });
      expect(rows.map((r) => r['credits']), [240, 120, 0, 0]);
      expect(rows.last['owned'], 2);
      expect(rows.last['result'], 'insufficientFunds');
      expect(rows.last['active'], rows[1]['active']);
      expect(fixture('fresh'), isNull);
    },
  );

  test(
    'inspection reflects bundled actions and configured sleep intervals',
    () {
      final report = describePlugins(plugins);
      expect(report['sleepGain'], 5);
      expect(report['sleepIntervalMs'], 5000);
      expect(
        (report['actions']! as Map<String, Object?>).keys,
        containsAll(['sleep', 'play', 'eat']),
      );
      expect(fixture('sleeping-kaiju')!.activeKaiju!.energy, 10);
      expect(fixture('roster')!.ownedKaijus.length, 2);
      expect(fixture('insufficient-credits')!.credits, 0);
    },
  );
}
