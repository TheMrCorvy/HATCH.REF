import 'dart:convert';
import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

/// Review signals, not a claim of semantic equivalence or an exact complexity score.
class _Bodies extends RecursiveAstVisitor<void> {
  final String path;
  final Map<String, String> bodies;
  _Bodies(this.path, this.bodies);

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    _check(node.name.lexeme, node.functionExpression.body);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    _check(node.name.lexeme, node.body);
  }

  void _check(String name, FunctionBody body) {
    final tokens = <String>[];
    for (var token = body.beginToken; ;) {
      tokens.add(token.lexeme);
      if (token == body.endToken) break;
      token = token.next!;
    }
    const branches = {
      'if',
      'for',
      'while',
      'case',
      'catch',
      '&&',
      '||',
      '??',
      '?',
    };
    final count = tokens.where(branches.contains).length;
    final here = '$path:$name';
    if (count >= 15) {
      stdout.writeln('Review complexity: $here ($count branch tokens)');
    }
    if (tokens.length < 50) return;
    final prior = bodies.putIfAbsent(jsonEncode(tokens), () => here);
    if (prior != here) {
      stdout.writeln('Review duplicate body: $here and $prior');
    }
  }
}

Set<String> inspectSources() {
  final graph = <Uri, Set<Uri>>{};
  final bodies = <String, String>{};
  final lib = Directory('lib').absolute.uri;
  for (final file
      in Directory('lib').listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.dart')) continue;
    final path = file.path.replaceAll('\\', '/');
    final unit = parseString(content: file.readAsStringSync(), path: path).unit;
    unit.accept(_Bodies(path, bodies));
    final uri = file.absolute.uri;
    final edges = graph[uri] = <Uri>{};
    for (final directive in unit.directives.whereType<UriBasedDirective>()) {
      final names = [
        directive.uri.stringValue,
        if (directive is NamespaceDirective)
          for (final cfg in directive.configurations) cfg.uri.stringValue,
      ];
      for (final name in names.whereType<String>()) {
        const prefix = 'package:tamagotchi_mobile/';
        final target =
            name.startsWith(prefix)
                ? lib.resolve(name.substring(prefix.length))
                : uri.resolve(name);
        if (target.isScheme('file')) edges.add(target);
      }
    }
  }
  final visited = <Uri>{};
  void visit(Uri file) {
    if (!visited.add(file)) return;
    for (final next in graph[file] ?? const <Uri>{}) {
      visit(next);
    }
  }

  visit(lib.resolve('main.dart'));
  return {
    for (final uri in graph.keys.where((u) => !visited.contains(u)))
      'lib/${uri.path.substring(lib.path.length)}',
  };
}

void main() {
  for (final file in inspectSources()) {
    stdout.writeln('Outside entrypoint: $file');
  }
}
