import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/shared/terminal_shell.dart';
import 'models/kaiju_state.dart';
import 'core/widgets/retro_bottom_nav.dart';
import 'features/evolution/view/evo_teaser_screen.dart';
import 'features/room/logic/room_lifecycle.dart';
import 'features/room/view/room_screen.dart';
import 'features/settings/view/settings_screen.dart';
import 'features/store/view/kaiju_store_screen.dart';
import 'features/switch/view/swap_screen.dart';
import 'plugins/executors/generic_customization_renderer.dart';

import 'plugins/plugin_registry.dart';
import 'state/inventory_notifier.dart';
import 'state/kaiju_state_notifier.dart';
import 'state/settings_notifier.dart';

class UnixTamagotchiApp extends ConsumerStatefulWidget {
  final bool useGoogleFontsNetwork;

  const UnixTamagotchiApp({super.key, this.useGoogleFontsNetwork = true});

  @override
  ConsumerState<UnixTamagotchiApp> createState() => _UnixTamagotchiAppState();
}

class _UnixTamagotchiAppState extends ConsumerState<UnixTamagotchiApp> {
  AppTab? _selectedTab;
  KaijuInstance? _preview;

  void _selectTab(AppTab tab) {
    if ((_selectedTab ?? AppTab.room) == AppTab.room && tab != AppTab.room) {
      ref.read(gameStateProvider.notifier).interruptTransient();
    }
    setState(() {
      _selectedTab = tab;
      _preview = null;
    });
  }

  void _openRoom() => _selectTab(AppTab.room);
  void _openEvolution(KaijuInstance kaiju) => setState(() => _preview = kaiju);

  Widget _screenFor(AppTab tab) => switch (tab) {
    AppTab.room => RoomScreen(
      onOpenShopRequested: () => _selectTab(AppTab.shop),
    ),
    AppTab.shop => KaijuStoreScreen(onAcquiredNavigateToRoom: _openRoom),
    AppTab.swap => SwapScreen(
      onDeployedNavigateToRoom: _openRoom,
      onViewGrowth: _openEvolution,
    ),
    AppTab.settings => SettingsScreen(onViewGrowth: _openEvolution),
  };

  @override
  Widget build(BuildContext context) {
    ref.watch(roomLifecycleProvider);
    final activePaletteId = ref.watch(
      settingsProvider.select((s) => s.activePaletteId),
    );
    final registry = ref.watch(pluginRegistryProvider);
    final tab =
        _selectedTab ??
        (ref.watch(ownedKaijusProvider.select((owned) => owned.isEmpty))
            ? AppTab.shop
            : AppTab.room);

    final palettePlugins = registry.palettes;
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
      home: PopScope(
        canPop: _preview == null,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _preview != null) _selectTab(tab);
        },
        child: TerminalShell(
          tab: tab,
          onSelect: _selectTab,
          preview: _preview != null,
          child:
              _preview == null
                  ? _screenFor(tab)
                  : EvoTeaserScreen(
                    kaiju: _preview!,
                    onReturn: () => _selectTab(tab),
                  ),
        ),
      ),
    );
  }
}
