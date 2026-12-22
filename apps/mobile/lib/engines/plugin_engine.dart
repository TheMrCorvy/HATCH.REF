import 'dart:convert';
import 'package:flutter/services.dart';
import '../const/api_routes.dart';
import '../handlers/call_fake_backend_handler.dart';

class PluginEngine {
  Future<({Object? manifest, Object? publicResponse})> load() async {
    final manifest = await rootBundle.loadString(
      'assets/manifests/poc_default_manifest.json',
    );
    final response = await callFakeBackendHandler(ApiRoute.plugins);
    return (manifest: jsonDecode(manifest), publicResponse: response);
  }
}
