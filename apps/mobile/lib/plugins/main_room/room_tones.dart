import 'dart:ui';
import '../scene_art.dart';

const ink = Color(0xff000000);
const white = Color(0xffffffff);
const steel = Color(0xff646464);
const silver = Color(0xffadadad);

extension RoomTones on SceneArt {
  Color get seam => light.tone(168, 177);
  Color get floor => light.tone(229, 238);
  Color get shadow => light.tone(98, 116);
  Color get cloth => light.tone(168, 196);
}
