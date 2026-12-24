import 'dart:convert';
import 'package:flutter/services.dart';
import '../const/api_routes.dart';

/// Builds the JSON response for an API route from bundled assets.
Future<Map<String, Object?>> callFakeBackendHandler(ApiRoute route) async {
  switch (route) {
    case ApiRoute.plugins:
      final room = await rootBundle.loadString(
        'assets/plugin_data/main_room.json',
      );
      final city = await rootBundle.loadString('assets/plugin_data/city.json');
      return {
        'plugins': [jsonDecode(room), jsonDecode(city)],
      };
  }
}
