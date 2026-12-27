// Same Flame tester compatibility import as main_room_layout_test.
// ignore: implementation_imports
import 'package:flame_test/src/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/dither_engine/kaiju_game.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_definition.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/procedural_pixel_renderer.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/room_lighting.dart';
import 'package:tamagotchi_mobile/plugins/city/city_frame.dart';

void main() {
  for (final type in kaijuCatalog) {
    FlameTester(
      () => KaijuGame(kaijuDef: type, scenarioKey: 'city'),
    ).testGameWidget(
      '${type.displayName} walks to one core and back, then fires',
      setUp: (game, tester) async => game.ready(),
      verify: (game, tester) async {
        final actor =
            game.world.children.whereType<ProceduralKaijuComponent>().single;
        final scene =
            game.world.children
                .whereType<ProceduralScenarioLayerComponent>()
                .single;
        void show(String action, int revision) => game.updateState(
          kaijuDef: type,
          scenarioKey: 'city',
          action: action,
          actionRevision: revision,
          lighting: const RoomLighting.noon(),
          doorCloseDurationMs: 1200,
          transitionDurationMs: 4000,
        );
        show('eating', 1);
        game.update(.36);
        expect(actor.position.x, lessThan(roomAnchor().x));
        expect(actor.walkDistance, greaterThan(0));
        game.update(1);
        expect(actor.city, same(scene.city));
        expect(actor.city.pan, CityFrame.plantPan);
        expect(
          actor.position.x - actor.city.pan,
          roomAnchor().x - CityFrame.plantDistance,
        );
        game.update(.60);
        expect(actor.city.lift, 1);
        expect(actor.city.jaw, 1);
        game.update(.20);
        expect(actor.city.bite, closeTo(1, .001));
        expect(actor.city.jaw, 0);
        game.update(.80);
        expect(actor.city.returning, isTrue);
        expect(
          actor.walkDistance,
          inExclusiveRange(0, CityFrame.plantDistance),
        );
        game.update(1.04);
        expect(actor.position, roomAnchor());
        expect(actor.city.returning, isFalse);
        expect(actor.city.pan, 0);

        show('playing', 2);
        game.update(1.4);
        expect(actor.city.charge, 1);
        expect(scene.city.damage, isNotNull);
        show('eating', 3);
        expect(actor.city.play, 0);
        expect(actor.city.damage, isNotNull);
        game.update(1.7);
        expect(actor.city.pan, CityFrame.plantPan);
        show('walking_out', 4);
        expect(actor.position, roomAnchor());
        expect(scene.city.pan, 0);
        expect(actor.city.eat, 0);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
