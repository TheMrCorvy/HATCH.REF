import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'dart:ui';

// Same Flame tester compatibility import as procedural_pixel_renderer_test.
// ignore: implementation_imports
import 'package:flame_test/src/flame_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/dither_engine/kaiju_game.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/kaiju_definition.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/procedural_pixel_renderer.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/room_lighting.dart';
import 'package:tamagotchi_mobile/plugins/main_room/main_room_layout.dart';
import 'package:tamagotchi_mobile/plugins/main_room/main_room_scene_renderer.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';

void main() {
  final registry = PluginRegistry();
  test(
    'the closed bottom wall is seamless across the entire doorway',
    () async {
      final recorder = PictureRecorder();
      MainRoomSceneRenderer.render(Canvas(recorder), const RoomLighting.noon());
      final picture = recorder.endRecording();
      final image = await picture.toImage(256, 256);
      picture.dispose();
      final data = (await image.toByteData())!;
      image.dispose();
      for (var y = MainRoomLayout.threshold.toInt(); y < 256; y++) {
        final row = 256 * y;
        final wall = data.getUint32(4 * (row + 8));
        for (int x = 9; x < 248; x++) {
          if (data.getUint32(4 * (row + x)) != wall) {
            fail('Unexpected door detail at ($x, $y)');
          }
        }
      }
    },
  );

  FlameTester(
    () => KaijuGame(kaijuDef: pipscaleDefinition, currentAction: 'waking'),
  ).testGameWidget(
    'remounting a wake restores its elapsed pose instead of teleporting to the aisle',
    setUp: (game, tester) async {
      await game.ready();
    },
    verify: (game, tester) async {
      game.updateState(
        kaijuDef: pipscaleDefinition,
        action: 'waking',
        scenarioKey: 'main_room',
        actionRevision: 0,
        lighting: const RoomLighting.noon(),
        doorCloseDurationMs: 1200,
        transitionDurationMs: 1800,
        elapsedTravel: const Duration(milliseconds: 300),
      );
      final actor =
          game.world.children.whereType<ProceduralKaijuComponent>().single;
      expect(actor.motion.pose.curl, inExclusiveRange(0, 1));
      expect(actor.position.y, lessThan(MainRoomLayout.mattress.bottom));
      game.update(1.5);
      expect(actor.position.y, MainRoomLayout.standingY);
    },
  );
  for (final type in kaijuCatalog) {
    FlameTester(() => KaijuGame(kaijuDef: type)).testGameWidget(
      '${type.displayName} enters from below, sleeps on the mattress and leaves through the same opening',
      setUp: (game, tester) async {
        await registry.loadBundledManifest();
        await game.ready();
      },
      verify: (game, tester) async {
        final actor =
            game.world.children.whereType<ProceduralKaijuComponent>().single;
        final room =
            game.world.children
                .whereType<ProceduralScenarioLayerComponent>()
                .single;
        final anchor =
            registry
                .current
                .scenarios[const ScenarioKey('main_room')]!
                .kaijuAnchorPoint;
        void show(
          String action,
          int revision, {
          String scene = 'main_room',
          int ms = 800,
          int elapsedMs = 0,
        }) {
          game.updateState(
            kaijuDef: type,
            scenarioKey: scene,
            action: action,
            actionRevision: revision,
            lighting: const RoomLighting.noon(),
            doorCloseDurationMs: 1200,
            transitionDurationMs: ms,
            elapsedTravel: Duration(milliseconds: elapsedMs),
          );
        }

        expect(actor.position, anchor);
        expect(room.doorOpen, 0);
        // Reopening midway through the city exit resumes at half the distance.
        show('walking_out', 1, scene: 'city', ms: 2200, elapsedMs: 1100);
        final midpoint = actor.position.x;
        show('walking_out', 1, scene: 'city', ms: 2200);
        expect(actor.position.x, midpoint);
        game.update(1.1);
        expect(actor.position.x, midpoint - 104);
        expect(actor.position.x, lessThan(-64));
        show('fade_from_black', 2);
        expect(actor.position.y, greaterThanOrEqualTo(320));
        expect(actor.position.x, MainRoomLayout.doorwayX);
        expect(room.doorOpen, 0);
        game.update(0.22);
        expect(room.doorOpen, closeTo(0.5, 0.001));
        game.update(0.58);
        expect(room.doorOpen, 1);
        expect(actor.position.y, MainRoomLayout.threshold);
        expect(actor.roomWalk, RoomWalk.up);

        show('closing_door', 3);
        game.update(0.48);
        expect(room.doorOpen, 1);
        expect(
          actor.position.y,
          inExclusiveRange(anchor.y, MainRoomLayout.threshold),
        );
        game.update(0.48);
        expect(actor.position, anchor);
        expect(room.doorOpen, closeTo(0.5, 0.001));
        show('closing_door', 3); // A rebuild must not rewind the door.
        game.update(0.25);
        expect(room.doorOpen, 0);

        show('sleeping', 4);
        game.update(4);
        expect(actor.motion.resting, isTrue);
        for (var i = 0; i < 13; i++) {
          await tester.runAsync(() => _checkSleepingPixels(actor));
          game.update(.25);
        }
        // Reaching the Energy cap goes straight to idle without a trip.
        final curled = actor.position.clone();
        show('idle', 4);
        expect(actor.position, curled);
        expect(actor.poseAction, 'waking');
        game.update(1.2);
        expect(actor.position.y, inExclusiveRange(curled.y, anchor.y));
        expect(room.doorOpen, 0);
        game.update(.7);
        expect(actor.position, anchor);
        expect(actor.poseAction, 'idle');
        show('sleeping', 5);
        game.update(4);
        show('waking', 6, ms: 1800);
        game.update(1.8);
        expect(actor.position, anchor);
        expect(room.doorOpen, 0);

        show('walking_out', 7, ms: 2200);
        game.update(1.3);
        expect(actor.roomWalk, RoomWalk.down);
        expect(actor.position.x, MainRoomLayout.doorwayX);
        expect(actor.position.y, greaterThan(anchor.y));
        expect(room.doorOpen, 1);
        game.update(1);
        expect(actor.position.y, greaterThanOrEqualTo(320));
        show('fade_from_black', 8, scene: 'city');
        expect(actor.position.x, greaterThan(roomAnchor().x));
        game.update(.8);
        expect(actor.position, roomAnchor());
        expect(room.doorOpen, 0);
      },
    );
  }
}

// The curled pose fills only the lower half of the frame. Include the tail
// and shadow when checking that the visible pixels fit on the bed.
Future<void> _checkSleepingPixels(ProceduralKaijuComponent actor) async {
  final recorder = PictureRecorder();
  actor.renderTree(Canvas(recorder));
  final picture = recorder.endRecording();
  final image = await picture.toImage(256, 256);
  picture.dispose();
  final data = (await image.toByteData())!;
  image.dispose();
  var visible = 0;
  for (var i = 0; i < 256 * 256; i++) {
    if (data.getUint8(4 * i + 3) == 0) continue;
    final point = Offset((i % 256).toDouble(), (i ~/ 256).toDouble());
    if (!MainRoomLayout.mattress.contains(point)) {
      fail('Sleeping sprite extends past the mattress at $point');
    }
    visible++;
  }
  expect(visible, greaterThan(0));
}
