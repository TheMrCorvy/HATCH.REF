/// API paths used by the local PoC facade and future backend client.
enum ApiRoute {
  plugins('/plugins');

  const ApiRoute(this.path);
  final String path;
}

/// Restrictions advertised by plugin action metadata.
enum ActionRestriction {
  onlyFromAssociatedScenario('only_from_associated_scenario'),
  pluginsShouldKnowPublicActionInfo('plugins_should_know_public_action_info');

  const ActionRestriction(this.wireValue);
  final String wireValue;

  static ActionRestriction parse(String value) => values.firstWhere(
    (restriction) => restriction.wireValue == value,
    orElse: () => throw FormatException('Unknown action restriction: $value'),
  );
}
