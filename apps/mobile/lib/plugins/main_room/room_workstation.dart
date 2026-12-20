part of 'main_room_scene_renderer.dart';

extension _Workstation on _RoomArt {
  void desk() {
    canvas.save();
    canvas.translate(17, 123);
    bevel(4, 6, 84, 58, 3, shadow);
    bevel(0, 0, 84, 58, 3, _ink);
    bevel(3, 3, 78, 49, 2, _white);
    block(5, 52, 74, 3, _silver);
    for (final x in [4.0, 72.0]) {
      block(x, 57, 8, 5, _ink);
    }

    // Monitor seen over its top edge, support neck and stand.
    bevel(27, 16, 26, 10, 2, _ink);
    block(30, 22, 20, 2, _silver);
    block(35, 9, 10, 12, _ink);
    block(38, 12, 4, 7, _steel);
    bevel(16, 6, 48, 11, 2, _ink);
    block(19, 8, 42, 2, _silver);
    block(19, 12, 42, 2, cloth);
    block(56, 12, 3, 2, _white);

    // Separate keys, space bar and mouse with a wheel.
    bevel(17, 30, 44, 18, 2, _ink);
    for (double y = 32; y < 44; y += 4) {
      for (double x = 20; x < 59; x += 5) {
        block(x, y, 3, 2, _white);
      }
    }
    block(28, 44, 21, 2, _white);
    bevel(65, 31, 11, 16, 3, _ink);
    bevel(67, 33, 7, 11, 2, cloth);
    block(69, 33, 3, 5, _ink);

    // Handle and dark coffee inside a bright ceramic rim.
    block(8, 25, 5, 6, _ink);
    bevel(5, 15, 12, 12, 3, _ink);
    bevel(7, 17, 8, 8, 2, _white);
    block(9, 19, 4, 4, _steel);
    canvas.restore();
  }

  void chair() {
    canvas.save();
    canvas.translate(57, 210);
    bevel(-22, -15, 52, 48, 8, shadow);
    for (final side in [-1.0, 1.0]) {
      // Casters extend past the seat in all four corners.
      for (final y in [-23.0, 17.0]) {
        block(20 * side - 4, y, 8, 7, _ink);
        block(20 * side - 2, y + 2, 4, 2, _silver);
      }
    }
    bevel(-19, -22, 38, 43, 5, _ink);
    bevel(-16, -19, 32, 34, 4, _silver);
    bevel(-14, -17, 28, 26, 4, cloth);
    block(-10, -16, 20, 2, _white);
    for (final x in [-27.0, 18.0]) {
      bevel(x, -13, 9, 26, 2, _ink);
      block(x + 3, -10, 3, 18, _silver);
    }
    // Curved padded back wraps toward the armrests.
    bevel(-23, 11, 46, 14, 3, _ink);
    block(-16, 21, 32, 7, _ink);
    block(-19, 14, 38, 4, _silver);
    block(-14, 18, 28, 3, _white);
    canvas.restore();
  }
}
