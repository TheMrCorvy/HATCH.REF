import 'dart:convert';
import 'package:flutter/services.dart';
import '../const/api_routes.dart';

/// Returns a backend-shaped JSON response for an API route in the offline PoC.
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
