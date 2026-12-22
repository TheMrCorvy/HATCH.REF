import 'dart:convert';
import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:yaml/yaml.dart';

class _AssetReferences extends RecursiveAstVisitor<void> {
  final paths = <String>{};

  void sprite(String name) {
    if (name.contains('://')) return;
    final path = 'assets/sprites/$name';
    if (File(path).existsSync()) paths.add(path);
  }

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    final text = node.value;
    if (text.startsWith('assets/') && !text.endsWith('/')) {
      paths.add(text);
    } else if (text.startsWith('kaijus/') || text.startsWith('scenarios/')) {
      sprite(text);
    }
  }
}

/// Check Flutter packaging, direct references and local manifest paths.
/// Missing sprite files intentionally select the PoC procedural renderer.
void main() {
  final pub = loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
  final flutter = pub['flutter'] as YamlMap;
  final assets = (flutter['assets'] as YamlList).cast<String>();
  final shaders = (flutter['shaders'] as YamlList).cast<String>();
  final packaged = <String>{};
  final problems = <String>[];
  for (final path in [...assets, ...shaders]) {
    if (!path.endsWith('/')) {
      packaged.add(path);
      if (!File(path).existsSync()) problems.add('Missing asset $path');
    } else {
      for (final file in Directory(path).listSync().whereType<File>()) {
        final name = file.uri.pathSegments.last;
        if (name != '.gitkeep') packaged.add('$path$name');
      }
    }
  }
  final references = _AssetReferences();
  for (final source
      in Directory('lib').listSync(recursive: true).whereType<File>()) {
    if (!source.path.endsWith('.dart')) continue;
    parseString(content: source.readAsStringSync()).unit.accept(references);
  }
  // The manifest stores local sprite paths relative to the Flame cache.
  for (final path in packaged.where((p) => p.endsWith('.json'))) {
    if (!File(path).existsSync()) continue;
    jsonDecode(
      File(path).readAsStringSync(),
      reviver: (key, value) {
        if (key == 'sprite' && value is String) references.sprite(value);
        return value;
      },
    );
  }
  for (final path in references.paths.difference(packaged)) {
    problems.add('Unregistered asset $path');
  }
  for (final path in packaged.difference(references.paths)) {
    if (path.startsWith('assets/sprites/')) {
      stdout.writeln('Review dynamically loaded sprite $path');
    } else {
      problems.add(
        'No asset reference found for $path. Check dynamic loaders before removal.',
      );
    }
  }
  if (problems.isNotEmpty) throw StateError(problems.join('\n'));
  stdout.writeln('Verified ${packaged.length} packaged assets and shaders.');
}
