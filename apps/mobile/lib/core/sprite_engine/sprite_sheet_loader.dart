import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flutter/services.dart';

final _spriteImages = Images(prefix: 'assets/sprites/');

Future<Image?> loadSpriteSheet(String asset) async {
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    if (!manifest.listAssets().contains('${_spriteImages.prefix}$asset')) {
      return null;
    }
    return await _spriteImages.load(asset);
  } catch (_) {
    return null;
  }
}

class SpriteSheetLoader {
  final Future<Image?> Function(String) load;
  int _request = 0;

  SpriteSheetLoader({this.load = loadSpriteSheet});

  Future<void> select(String asset, void Function(Image?) onSelected) async {
    final request = ++_request;
    final image = await load(asset);
    if (request == _request) onSelected(image);
  }
}
