import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/room_lighting.dart';
import 'package:tamagotchi_mobile/plugins/main_room/main_room_layout.dart';
import 'package:tamagotchi_mobile/plugins/main_room/main_room_scene_renderer.dart';
import 'package:tamagotchi_mobile/plugins/city/city_scene_renderer.dart';
import 'package:tamagotchi_mobile/plugins/plugin_registry.dart';
import 'package:tamagotchi_mobile/plugins/scene_element.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'bundled scenes match fallback order, placements and sleep anchor',
    () async {
      final snapshot = await PluginRegistry().loadBundledManifest();
      for (final (name, expected) in [
        ('main_room', MainRoomSceneRenderer.elements),
        ('city', CitySceneRenderer.elements),
      ]) {
        final actual = snapshot.scenarios[ScenarioKey(name)]!.elements!;
        expect(actual.clear, throwsUnsupportedError);
        expect(
          actual.map((e) => (e.plugin, e.x, e.y)),
          expected.map((e) => (e.plugin, e.x, e.y)),
        );
        if (name == 'main_room') {
          final bed = actual.singleWhere((e) => e.plugin == ScenePlugin.bed);
          expect(Offset(bed.x, bed.y), MainRoomLayout.mattress.topLeft);
        }
      }
    },
  );
  test(
    'two standalone chairs keep local offsets without painting the room',
    () async {
      final recorder = PictureRecorder();
      MainRoomSceneRenderer.render(
        Canvas(recorder),
        const RoomLighting.noon(),
        parts: const [
          SceneElement(ScenePlugin.chair, 40, 40),
          SceneElement(ScenePlugin.chair, 120, 40),
        ],
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(160, 80);
      picture.dispose();
      final bytes = (await image.toByteData())!;
      image.dispose();
      int pixel(int x, int y) => bytes.getUint32((y * 160 + x) * 4);
      expect(pixel(40, 40), isNonZero);
      expect(pixel(0, 0), 0);
      for (var y = 0; y < 80; y++) {
        for (var x = 0; x < 80; x++) {
          if (pixel(x, y) != pixel(x + 80, y)) fail('Chair mismatch at $x,$y');
        }
      }
    },
  );
}
