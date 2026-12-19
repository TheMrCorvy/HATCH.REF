// flame_test 1.19.2 exports a DebugTextRenderer incompatible with Flame
// 1.38.2. Import only the tester until the package implements copyWithPaint.
// ignore: implementation_imports
import 'package:flame_test/src/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_definition.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/procedural_pixel_renderer.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';

void main() {
  for (final type in kaijuCatalog) {
    final specimen = ProceduralKaijuComponent(kaijuType: type.kaijuType);
    flameGame.testGameWidget(
      '${type.displayName} stays on the lower street through all poses',
      setUp: (game, tester) async {
        await PluginRegistry().loadBundledPocManifest();
        await game.world.ensureAdd(specimen);
      },
      verify: (game, tester) async {
        final room = PluginRegistry().getScenario('default_room')!;
        expect(roomFloor, 224);
        expect(room.kaijuAnchorPoint.y, 180);
        for (final action in type.actions.keys) {
          specimen.startAction(action);
          await tester.pump(const Duration(milliseconds: 300));
          expect(specimen.position, room.kaijuAnchorPoint);
          expect(specimen.actionState, action);
          expect(tester.takeException(), isNull);
        }
      },
    );
  }
}
