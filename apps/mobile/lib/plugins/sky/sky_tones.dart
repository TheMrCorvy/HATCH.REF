import 'dart:ui';
import '../scene_art.dart';

const white = Color(0xffffffff);

extension SkyTones on SceneArt {
  Color get disc => light.isDay ? light.tone(45, 112) : white;
}
