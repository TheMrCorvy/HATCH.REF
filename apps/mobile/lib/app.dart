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
  int? _currentTabIndex;
  bool _showingEvoTeaser = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final ownedKaijus = ref.watch(ownedKaijusProvider);
    final registry = ref.watch(pluginRegistryProvider);

    // Per Design/04: If no Kaijus are owned on first launch, default to 02:SHOP (index 1)
    final effectiveTab =
        _currentTabIndex ?? (ownedKaijus.isEmpty ? 1 : 0);

    final palettePlugins =
        registry.getCustomizationsByCategory(CustomizationCategory.palette);
    final activePalette = GenericCustomizationRenderer.resolvePalette(
      activePaletteId: settings.activePaletteId,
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
                      ? EvoTeaserScreen(
                          onReturn: () {
                            setState(() {
                              _showingEvoTeaser = false;
                            });
                          },
                        )
                      : _buildTabContent(effectiveTab),
                ),
                RetroBottomNav(
                  currentIndex: effectiveTab,
                  onIndexChanged: (index) {
                    ref
                        .read(settingsProvider.notifier)
                        .triggerKeystrokeFeedback();
                    setState(() {
                      _showingEvoTeaser = false;
                      _currentTabIndex = index;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(int tabIndex) {
    switch (tabIndex) {
      case 0:
        return RoomScreen(
          onOpenShopRequested: () {
            setState(() {
              _currentTabIndex = 1;
            });
          },
        );
      case 1:
        return KaijuStoreScreen(
          onAcquiredNavigateToRoom: () {
            setState(() {
              _currentTabIndex = 0;
            });
          },
        );
      case 2:
        return SwapScreen(
          onDeployedNavigateToRoom: () {
            setState(() {
              _currentTabIndex = 0;
            });
          },
          onOpenEvoMgr: () {
            setState(() {
              _showingEvoTeaser = true;
            });
          },
        );
      case 3:
      default:
        return SettingsScreen(
          onOpenEvoMgr: () {
            setState(() {
              _showingEvoTeaser = true;
            });
          },
        );
    }
  }
}
