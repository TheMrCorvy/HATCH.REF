import 'dart:convert';
import 'dart:io';
import 'check_structure.dart' show inspectSources;

typedef Json = Map<String, Object?>;

Future<Set<String>> scan(String kind, {bool tests = false}) async {
  final files = kind == 'unusedFiles';
  final command = files ? 'check-unused-files' : 'check-unused-code';
  final result = await Process.run(Platform.resolvedExecutable, [
    'run',
    'dart_code_linter:metrics',
    command,
    'lib',
    if (tests) 'test',
    if (!files) '--analyze-public-members',
    '--reporter=json',
    '--fatal-unused',
  ]);
  // DCL 4.4.5 writes no JSON on a clean scan. With --fatal-unused it
  // exits 1 and writes a report for findings, after any spinner output.
  final output = result.stdout as String;
  final start = output.indexOf('{"formatVersion":');
  if (result.exitCode == 0 && start < 0) return {};
  if (result.exitCode != 1 || start < 0) {
    throw StateError('$command failed: ${result.stderr}\n$output');
  }
  final report = jsonDecode(output.substring(start)) as Json;
  if (report['formatVersion'] != (files ? 2 : 3)) {
    throw FormatException('Unsupported $command report');
  }
  final found = <String>{};
  for (final row in (report[kind] as List<Object?>).cast<Json>()) {
    final path = (row['path'] as String).replaceAll('\\', '/');
    if (path.startsWith('test/')) continue;
    if (files) {
      found.add(path);
      continue;
    }
    for (final issue in (row['issues'] as List<Object?>).cast<Json>()) {
      found.add('$path#${issue["declarationName"]}');
    }
  }
  return found;
}

Future<void> main() async {
  final files = inspectSources()..addAll(await scan('unusedFiles'));
  final declarations = await scan('unusedCode');
  final includingTests = await scan('unusedCode', tests: true);
  final findings = {
    for (final file in files) 'file $file',
    for (final item in declarations)
      if (!files.contains(item.split('#').first))
        '${includingTests.contains(item) ? "unused" : "test-only"} $item',
  };
  final reviewed =
      jsonDecode(File('tool/reviewed_usage.json').readAsStringSync()) as Json;
  final pending = findings.difference(reviewed.keys.toSet());
  final stale = reviewed.keys.toSet().difference(findings);
  for (final key in findings.toList()..sort()) {
    stdout.writeln('${pending.contains(key) ? "REVIEW" : "Reviewed"} $key');
  }
  if (pending.isNotEmpty ||
      stale.isNotEmpty ||
      reviewed.values.any((v) => v is! String || v.trim().isEmpty)) {
    for (final item in stale) {
      stderr.writeln('Remove stale exception: $item');
    }
    throw StateError(
      'Review new and stale findings in tool/reviewed_usage.json.',
    );
  }
}
