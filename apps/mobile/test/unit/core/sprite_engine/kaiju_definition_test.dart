import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_definition.dart';

void main() {
  test('each specimen has independent animation rows and idle fallback', () {
    for (final specimen in kaijuCatalog) {
      expect(
        specimen.getAnimationData('unknown'),
        same(specimen.actions['idle']),
      );
      for (final (action, count, seconds) in [
        ('idle', 4, 0.25),
        ('eating', 4, 0.20),
        ('sleeping', 2, 0.60),
        ('playing', 6, 0.12),
      ]) {
        final frames = specimen.getAnimationData(action).frames;
        expect(frames, hasLength(count));
        expect(frames.map((frame) => frame.stepTime), everyElement(seconds));
      }
    }
    expect(
      godzillaDefinition.actions['idle'],
      isNot(same(cyberGodzillaDefinition.actions['idle'])),
    );
  });
}
