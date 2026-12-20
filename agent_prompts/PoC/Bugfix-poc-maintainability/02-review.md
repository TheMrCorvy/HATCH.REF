# Review corrections

## Step 1

Fresh workers in apps/mobile replace remaining dynamic JSON values with Object?
and checked conversions. Keep saved keys and public constructors compatible.

- State worker owns lib/models, lib/state/offline_storage_service.dart,
  lib/features/settings/settings_state.dart and test/settings_preferences_test.dart.
  Fix prefer_const_literals_to_create_immutables, guard restored game collections
  against mutation, and test immutability. Sync Architecture/06.
- Plugin worker owns lib/plugins. Check manifest maps and readers, preserve
  valid data and test invalid optional values. Sync Plugins/01.

Continue to Step 2.

## Step 2

Documentation worker corrects the accidental heading at the hex prefix in
Design/01 and the corrupted uniform index ranges in Design/06. Check against
app_palette.dart and dither_shader_filter.dart. Continue to Step 3.

## Step 3

UI worker reuses features/shared/terminal_sections.dart TerminalStripe
in settings_screen.dart and evo_teaser_screen.dart for identical padding,
and replaces magic settings subtab indices with typed selection. Sync Design/04.
Continue to Step 4.

## Step 4

Test worker makes the nested action fixture in test/unit/plugin_optional_fields_test.dart
constant to clear both analyzer findings. Move the new settings_preferences_test.dart
to test/unit alongside the other preference and state tests.
Return to lead for review and [final verification](01-refactor.md#step-4).
