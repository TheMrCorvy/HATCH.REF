import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/plugins/models/action_plugin_config.dart';
import 'package:tamagotchi_mobile/plugins/models/manifest_fields.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';

void main() {
  for (final invalid in [
    '[]',
    '{"actions":[1]}',
    '{"actions":[{"id":"eat","is_enabled":"false"}]}',
    '{"actions":[{"id":"eat","parameters":false}]}',
    '{"actions":[{"id":"eat","priority":"high"}]}',
    '{"actions":[{"id":"eat","valid_until":"never"}]}',
    '{"scenarios":[{"id":"room","layers":[null]}]}',
    '{"customizations":[{"id":"desk","stat_modifiers":{"hp":"1"}}]}',
  ]) {
    test('rejects malformed fields in $invalid', () async {
      final Object? candidate = jsonDecode(invalid);
      expect(
        () => decodeSnapshot(
          manifest:
              candidate is Map<String, Object?>
                  ? <String, Object?>{
                    'plugins': <Object?>[],
                    'actions': <Object?>[],
                    'scenarios': <Object?>[],
                    'customizations': <Object?>[],
                    ...candidate,
                  }
                  : candidate,
          publicResponse: const {'plugins': <Object?>[]},
        ),
        throwsFormatException,
      );
    });
  }

  test('preserves null defaults and numeric parameters', () {
    final action = ActionPluginConfig.fromJson(const {
      'id': 'eat',
      'priority': null,
      'is_enabled': null,
      'parameters': {'amount': 2, 'rate': 1.5},
    });
    expect(action.priority, 50);
    expect(action.isEnabled, isTrue);
    expect(action.parameters.integer('amount'), 2);
    expect(action.parameters.decimal('rate'), 1.5);
  });

  test('rejects non-string keys and non-finite numbers', () {
    final fields = <String, Object?>{
      'bad': {1: true},
      'rate': double.infinity,
    };
    expect(() => fields.fields('bad'), throwsFormatException);
    expect(() => fields.decimal('rate'), throwsFormatException);
  });
}
