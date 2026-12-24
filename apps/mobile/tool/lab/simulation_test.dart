import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'simulation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('simulate bundled actions and offline progression', () async {
    const input = String.fromEnvironment('LAB_INPUT');
    final config = decodePlan(input);
    final plugins = await PluginRegistry().loadBundledManifest();
    final result = simulate(plugins, config);
    const id = String.fromEnvironment('LAB_RUN');
    expect(id, matches(RegExp(r'^[0-9a-f-]{36}$')));
    await File('.dart_tool/lab-$id.json').writeAsString(jsonEncode(result));
  });
}
