import 'dart:convert';
import 'dart:io';

// Keep invalid source outside normal analysis. Each example must fail on the
// marked line for the expected reason, even when other diagnostics are added.
const _imports = """
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/care_outcome.dart';
import 'package:tamagotchi_mobile/state/kaiju_state_notifier.dart';
""";

const _valid = """
Future<CareOutcome> care(KaijuStateNotifier game) =>
    game.executePluginAction(const ActionKey('eat'));
SwitchResult select(KaijuStateNotifier game) =>
    game.switchActiveKaiju(const KaijuId('A'));
""";

const _errors = {
  'Future<CareOutcome> wrongKey(KaijuStateNotifier g) => g.executePluginAction(const ScenarioKey("city"));':
      'ARGUMENT_TYPE_NOT_ASSIGNABLE',
  'SwitchResult wrongItem(KaijuStateNotifier g) => g.switchActiveKaiju(const CatalogItemId("x"));':
      'ARGUMENT_TYPE_NOT_ASSIGNABLE',
  'Object wrongOffer(KaijuStateNotifier g) => g.buyKaiju(const KaijuId("A"));':
      'ARGUMENT_TYPE_NOT_ASSIGNABLE',
  'SwitchResult wrongReturn() => false;': 'RETURN_OF_INVALID_TYPE',
  'bool incomplete(CareOutcome c) => switch(c){ Applied()=>true,Rejected()=>false };':
      'NON_EXHAUSTIVE_SWITCH_EXPRESSION',
  'bool wrongPurchase(KaijuStateNotifier g) => g.buyKaiju(const CatalogItemId("x"));':
      'RETURN_OF_INVALID_TYPE',
  'Object injected(KaijuStateNotifier g) => g.buyKaiju(const CatalogItemId("x"),price:0);':
      'UNDEFINED_NAMED_PARAMETER',
};

Future<void> main() async {
  final dir = Directory('tool').createTempSync('contract_');
  final valid = File('${dir.path}/valid.dart');
  final invalid = File('${dir.path}/invalid.dart');
  try {
    valid.writeAsStringSync('$_imports$_valid');
    invalid.writeAsStringSync(_imports + _errors.keys.join('\n'));
    final expected = <int, String>{
      for (final (i, code) in _errors.values.indexed)
        i + _imports.split('\n').length: code,
    };
    final result = await Process.run(Platform.resolvedExecutable, [
      'analyze',
      '--format',
      'machine',
      '--fatal-infos',
      dir.path,
    ]);
    final output = result.stdout as String;
    for (final line in const LineSplitter().convert(output)) {
      final fields = line.split('|');
      if (fields.length < 6 ||
          fields.first != 'ERROR' ||
          !fields[3].endsWith('invalid.dart') ||
          expected.remove(int.parse(fields[4])) != fields[2]) {
        throw StateError('Unexpected analyzer output:\n$output');
      }
    }
    if (result.exitCode != 3 ||
        expected.isNotEmpty ||
        result.stderr.toString().trim().isNotEmpty) {
      throw StateError(
        'Missing or invalid diagnostics $expected\n$output\n${result.stderr}',
      );
    }
    stdout.writeln(
      'Contract checks passed. Valid calls accepted, ${_errors.length} invalid calls rejected.',
    );
  } finally {
    if (valid.existsSync()) valid.deleteSync();
    if (invalid.existsSync()) invalid.deleteSync();
    dir.deleteSync();
  }
}
