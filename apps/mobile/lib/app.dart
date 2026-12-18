import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/lcd_grid_background.dart';
import 'core/widgets/retro_bottom_nav.dart';
import 'features/evolution/view/evo_teaser_screen.dart';
import 'features/room/view/room_screen.dart';
import 'features/settings/view/settings_screen.dart';
import 'features/store/view/kaiju_store_screen.dart';
import 'features/switch/view/swap_screen.dart';
import 'plugins/executors/generic_customization_renderer.dart';
import 'plugins/models/customization_plugin_config.dart';
import 'plugins/plugin_registry.dart';
import 'state/inventory_notifier.dart';
import 'state/settings_notifier.dart';

class UnixTamagotchiApp extends ConsumerStatefulWidget {
  final bool useGoogleFontsNetwork;

  const UnixTamagotchiApp({
    super.key,
    this.useGoogleFontsNetwork = true,
  });

  @override
  ConsumerState<UnixTamagotchiApp> createState() => _UnixTamagotchiAppState();
}

class _UnixTamagotchiAppState extends ConsumerState<UnixTamagotchiApp> {
  AppTab? _selectedTab;
  bool _showingEvoTeaser = false;

  void _selectTab(AppTab tab) {
    setState(() {
      _selectedTab = tab;
      _showingEvoTeaser = false;
    });
  }

  void _openRoom() => _selectTab(AppTab.room);
  void _openEvolution() => setState(() => _showingEvoTeaser = true);

  Widget _screenFor(AppTab tab) => switch (tab) {
        AppTab.room =>
          RoomScreen(onOpenShopRequested: () => _selectTab(AppTab.shop)),
        AppTab.shop => KaijuStoreScreen(onAcquiredNavigateToRoom: _openRoom),
        AppTab.swap => SwapScreen(
            onDeployedNavigateToRoom: _openRoom, onOpenEvoMgr: _openEvolution),
        AppTab.settings => SettingsScreen(onOpenEvoMgr: _openEvolution),
      };

  @override
  Widget build(BuildContext context) {
    final activePaletteId =
        ref.watch(settingsProvider.select((s) => s.activePaletteId));
    final registry = ref.watch(pluginRegistryProvider);
    final tab = _selectedTab ??
        (ref.watch(ownedKaijusProvider.select((owned) => owned.isEmpty))
            ? AppTab.shop
            : AppTab.room);

    final palettePlugins =
        registry.getCustomizationsByCategory(CustomizationCategory.palette);
    final activePalette = GenericCustomizationRenderer.resolvePalette(
      activePaletteId: activePaletteId,
      palettePlugins: palettePlugins,
    );

    return MaterialApp(
      title: 'Unix Tamagotchi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTerminalTheme(
        activePalette,
        useGoogleFontsNetwork: widget.useGoogleFontsNetwork,
      ),
      home: Scaffold(
        body: SafeArea(
          child: LcdGridBackground(
            child: Column(
              children: [
                Expanded(
                  child: _showingEvoTeaser
                      ? EvoTeaserScreen(onReturn: () => _selectTab(tab))
                      : _screenFor(tab),
                ),
                RetroBottomNav(
                  currentTab: tab,
                  onTabChanged: (nextTab) {
                    ref
                        .read(settingsProvider.notifier)
                        .triggerKeystrokeFeedback();
                    _selectTab(nextTab);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
