import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/sprite_sheet_loader.dart';

void main() {
  test('late fallback cannot replace a newer specimen', () async {
    final first = Completer<Image?>();
    final loader = SpriteSheetLoader(
      load: (asset) => asset == 'first' ? first.future : Future<Image?>.value(),
    );
    final selections = <String>[];
    final pending = loader.select('first', (_) => selections.add('first'));
    await loader.select('second', (_) => selections.add('second'));
    first.complete(null);
    await pending;
    expect(selections, ['second']);
  });
}
