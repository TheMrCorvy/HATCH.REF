import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/const/api_routes.dart';
import 'package:tamagotchi_mobile/handlers/call_fake_backend_handler.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/engines/action_engine.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/kaiju_state.dart';
import '../fixtures.dart';

typedef Json = Map<String, Object?>;
Json record(Json parent, String key, [int index = 0]) =>
    (parent[key] as List<Object?>)[index] as Json;
Json params(Json root, int index) =>
    record(root, 'actions', index)['parameters'] as Json;
Json cityAction(Json root) =>
    record(record(root, 'plugins', 1), 'plugin_actions');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Json manifest;
  late Json response;
  late PluginRegistry registry;
  void load() => registry.replace(manifest: manifest, publicResponse: response);
  setUp(() async {
    registry = PluginRegistry();
    manifest =
        jsonDecode(
              await rootBundle.loadString(
                'assets/manifests/default_manifest.json',
              ),
            )
            as Json;
    response = await callFakeBackendHandler(ApiRoute.plugins);
    load();
  });

  final invalid = <String, void Function()>{
    'incomplete manifest': () => manifest.remove('customizations'),
    'missing public plugins': () => response.remove('plugins'),
    'unknown bundle': () => record(manifest, 'actions')['plugin_id'] = 'absent',
    'missing effect': () => cityAction(response)['action_key'] = 'missing',
    'duplicate scenario ID':
        () => record(response, 'plugins', 1)['plugin_scenario'] = 1,
    'unknown scene element':
        () =>
            record(
                  record(manifest, 'scenarios')['parameters'] as Json,
                  'elements',
                )['plugin'] =
                'absent',
    'invalid scene coordinate':
        () =>
            record(
                  record(manifest, 'scenarios')['parameters'] as Json,
                  'elements',
                )['x'] =
                'left',
    'unknown action':
        () => record(manifest, 'actions')['action_type'] = 'UNKNOWN',
    'unknown category':
        () => record(manifest, 'customizations')['category'] = 'UNKNOWN',
    'unknown age': () => record(manifest, 'actions')['min_age_phase'] = 'typo',
    'duplicate effect': () => record(manifest, 'actions')['id'] = 'play',
    'duplicate scenario': () => record(manifest, 'scenarios')['id'] = 'city',
    'owner mismatch': () => cityAction(response)['plugin_id'] = 7,
    'duplicate public ID': () => cityAction(response)['action_id'] = 2,
    'dangling target':
        () => record(manifest, 'actions')['target_scenario_id'] = 'missing',
    'conflicting target':
        () => record(manifest, 'actions')['target_scenario_id'] = 'main_room',
    'overridden route': () => params(manifest, 0)['scenario_id'] = 'main_room',
    'unsupported restriction':
        () => cityAction(response)['action_restrictions'] = ['unknown'],
    'fractional minimum': () => params(manifest, 2)['min_energy'] = 14.9,
    'wrong duration': () => params(manifest, 1)['door_close_ms'] = 'fast',
    'invalid rebuild duration':
        () =>
            (record(manifest, 'scenarios', 1)['parameters']
                    as Json)['rebuild_ms'] =
                0,
    'wrong role': () => params(manifest, 1)['recovery_stat'] = 'typo',
    'offline reward': () => params(manifest, 1)['credit_reward'] = 100,
  };
  for (final entry in invalid.entries) {
    test('rejects ${entry.key} before snapshot replacement', () {
      final previous = registry.current;
      entry.value();
      expect(load, throwsFormatException);
      expect(registry.current, same(previous));
    });
  }
  test('reports field path and leaves loaded values immutable', () {
    params(manifest, 2)['min_energy'] = '15';
    expect(
      load,
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'path',
          contains('actions[2].parameters.min_energy'),
        ),
      ),
    );
    expect(registry.current.actions[play]!.action.minimumEnergy, 15);
    expect(registry.current.actions.clear, throwsUnsupportedError);
  });
  test(
    'custom keys, distinct numeric IDs and recovery thresholds work together',
    () {
      record(manifest, 'actions', 2)['id'] = 'fetch';
      record(
            record(response, 'plugins', 1),
            'plugin_actions',
            1,
          )['action_key'] =
          'fetch';
      record(response, 'plugins', 1)['plugin_scenario'] = 42;
      params(manifest, 2)['min_energy'] = 25;
      load();
      final k = KaijuInstance(
        id: const KaijuId('1'),
        kaijuType: const KaijuTypeKey('test'),
        nickname: 'Kai',
        lastInteractionTimestamp: DateTime.utc(2026),
        energy: 24,
        happiness: 0,
      );
      CareDecision check(ActionKey key, int energy) => resolveCare(
        target: k.copyWith(energy: energy),
        key: key,
        snapshot: registry.current,
      );
      expect(check(sleep, 24), isA<ReadyHere>());
      expect(check(sleep, 25), isA<Blocked>());
      expect(check(const ActionKey('fetch'), 24), isA<Blocked>());
      expect(check(const ActionKey('fetch'), 25), isA<TravelTo>());
    },
  );
  test('disabled scenarios remove dependent actions', () {
    record(manifest, 'scenarios', 1)['is_enabled'] = false;
    load();
    expect(registry.current.actions.keys, [sleep]);
  });
}
