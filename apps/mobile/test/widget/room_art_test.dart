import 'dart:math' as math;
import 'dart:ui';

// Same tester compatibility import as main_room_layout_test.
// ignore: implementation_imports
import 'package:flame_test/src/flame_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/dither_engine/dithered_viewport.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/celestial_sky_resources.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_definition.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/procedural_pixel_renderer.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/room_lighting.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/upper_sky.dart';
import 'package:tamagotchi_mobile/plugins/main_room/main_room_layout.dart';
import 'package:tamagotchi_mobile/plugins/main_room/main_room_scene_renderer.dart';

void main() {
  testWidgets(
    'portrait room paints the shared day and night sky above the walls',
    (tester) async {
      for (final light in [const RoomLighting.noon(), RoomLighting.at(0)]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: DitheredViewport(
              kaijuDef: godzillaDefinition,
              action: 'idle',
              actionRevision: 0,
              lighting: light,
            ),
          ),
        );
        final sky =
            tester
                .widgetList<CustomPaint>(find.byType(CustomPaint))
                .map((widget) => widget.painter)
                .whereType<UpperSky>()
                .single;
        await tester.runAsync(() async {
          const band = Rect.fromLTWH(0, 0, 256, 128);
          final actual = await _pixels(
            (c) => sky.paint(c, const Size(256, 384)),
            band,
          );
          final city = await _pixels(
            (c) => CelestialSkyResources().render(c, light),
            band,
          );
          expect(actual, orderedEquals(city));
        });
      }
    },
  );

  test('the door swings through 45 degrees with a fixed threshold', () async {
    Future<List<int>> room(double open) => _pixels(
      (c) => MainRoomSceneRenderer.render(
        c,
        const RoomLighting.noon(),
        doorOpen: open,
      ),
      const Rect.fromLTWH(0, 0, 256, 256),
    );
    final closed = await room(0);
    final halfway = await room(0.5);
    final open = await room(1);
    // Sample 40 pixels from the hinge along the diagonal and vertical leaf.
    const diagonal = 225 * 256 + 212;
    const upright = 216 * 256 + 242;
    expect(halfway[diagonal], isNot(closed[diagonal]));
    expect(open[diagonal], closed[diagonal]);
    expect(halfway[upright], closed[upright]);
    expect(open[upright], isNot(closed[upright]));
    for (int x = 175; x < 225; x++) {
      expect(halfway[254 * 256 + x], open[254 * 256 + x]);
    }
  });

  final actor = ProceduralKaijuComponent(
    kaijuType: godzillaDefinition.kaijuType,
  )..roomWalk = RoomWalk.up;
  flameGame.testGameWidget(
    'entering kaiju keeps both arms still while the feet alternate',
    setUp: (game, tester) => game.world.ensureAdd(actor),
    verify: (game, tester) async {
      await tester.runAsync(() async {
        actor.startAction('fade_from_black');
        actor.update(math.pi / 26);
        const arms = Rect.fromLTWH(40, 40, 48, 12);
        const feet = Rect.fromLTWH(40, 52, 48, 30);
        final hands = await _pixels(actor.render, arms);
        final firstStep = await _pixels(actor.render, feet);
        actor.update(math.pi / 13);
        expect(await _pixels(actor.render, arms), orderedEquals(hands));
        expect(
          await _pixels(actor.render, feet),
          isNot(orderedEquals(firstStep)),
        );
      });
    },
  );
}

Future<List<int>> _pixels(void Function(Canvas) draw, Rect bounds) async {
  final recorder = PictureRecorder();
  draw(Canvas(recorder)..translate(-bounds.left, -bounds.top));
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    bounds.width.toInt(),
    bounds.height.toInt(),
  );
  picture.dispose();
  final data = (await image.toByteData())!;
  image.dispose();
  return data.buffer.asUint32List();
}
