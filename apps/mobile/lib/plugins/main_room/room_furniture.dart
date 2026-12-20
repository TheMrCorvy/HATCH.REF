part of 'main_room_scene_renderer.dart';

extension _Bedroom on _RoomArt {
  void bed() {
    const pad = MainRoomLayout.mattress;
    canvas.save();
    canvas.translate(pad.left, pad.top);
    final w = pad.width, h = pad.height;

    // Raised rails with a thick headboard and two square end posts.
    bevel(-6, 0, w + 16, h + 12, 4, shadow);
    bevel(-9, -6, w + 15, h + 12, 3, _ink);
    block(-6, 0, 3, h, _silver);
    for (final y in [-9.0, h - 1]) {
      block(-11, y, 11, 10, _ink);
      block(-8, y + 2, 5, 5, _white);
    }
    bevel(0, 0, w, h, 3, _white);
    block(3, h - 4, w - 6, 4, cloth);

    // Pillow with a pinched seam and a small contact shadow.
    bevel(8, 12, 47, 58, 4, _silver);
    bevel(5, 8, 47, 58, 3, _ink);
    bevel(7, 10, 43, 54, 3, _white);
    block(9, 16, 3, 6, cloth);
    block(45, 52, 3, 6, cloth);
    block(11, 60, 34, 4, cloth);

    // Folded sheet and a stitched stripe at the foot of the quilt.
    block(56, 0, w - 59, h, cloth);
    block(56, 0, 3, h, _ink);
    block(59, 0, 10, h, _white);
    block(69, 0, 2, h, _steel);
    block(w - 21, 0, 3, h, _white);
    block(w - 15, 0, 6, h, _steel);
    block(w - 9, 0, 2, h, _white);
    block(59, h - 5, w - 62, 5, _silver);
    for (double x = 75; x < w - 21; x += 8) {
      block(x, 5, 4, 2, _white);
      block(x, h - 9, 4, 2, _white);
    }
    canvas.restore();
  }

  void cristal() {
    canvas.save();
    canvas.translate(48, 64);
    bevel(-16, -14, 40, 40, 8, shadow);
    bevel(-20, -20, 40, 40, 8, _ink);
    bevel(-17, -17, 34, 34, 7, _white);
    bevel(-13, -13, 26, 26, 5, _steel);
    // Stagger the cristal points so the base shows between them.
    for (final (dx, dy, count) in const [
      (-3.0, -2.0, 8),
      (2.0, -3.0, 9),
      (3.0, 1.0, 8),
      (1.0, 3.0, 6),
      (-3.0, 2.0, 7),
      (-1.0, -3.0, 5),
    ]) {
      for (var i = 1; i <= count; i++) {
        final r =
            i == count
                ? 3.0
                : i == count - 1
                ? 5.0
                : 7.0;
        block(i * dx - r, i * dy - r, r * 2, r * 2, _ink);
      }
      for (var i = 2; i < count; i++) {
        block(i * dx - 2, i * dy - 2, 5, 5, _silver);
        block(i * dx - 2, i * dy - 2, 2, 2, _white);
      }
    }
    canvas.restore();
  }
}
