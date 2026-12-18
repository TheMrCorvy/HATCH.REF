import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../models/age_phase.dart';
import '../../../plugins/plugin_registry.dart';
import '../../../state/inventory_notifier.dart';
import '../../../state/kaiju_state_notifier.dart';
import '../../../state/settings_notifier.dart';

class DynamicActionButtonBar extends ConsumerWidget {
  const DynamicActionButtonBar({super.key});

  IconData _iconForAction(String actionId) {
    switch (actionId) {
      case 'eat':
        return Icons.crop_square_sharp;
      case 'sleep':
        return Icons.tonality;
      case 'play':
        return Icons.grid_view_sharp;
      default:
        return Icons.terminal_sharp;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeKaiju = ref.watch(activeKaijuProvider);
    final registry = ref.watch(pluginRegistryProvider);
    final enabledActions = registry.getEnabledUserActions(
      kaijuPhase: activeKaiju?.agePhase ?? AgePhase.child,
    );

    if (enabledActions.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(builder: (context, constraints) {
      final buttonWidth = (constraints.maxWidth / enabledActions.length)
          .clamp(100.0, double.infinity)
          .toDouble();
      return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: enabledActions.map((actionConfig) {
              final animation = actionConfig.parameters['animation_sequence'];
              final isExecutingThis = animation is String &&
                  activeKaiju?.currentActionState == animation;
              return SizedBox(
                width: buttonWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3.0),
                  child: RetroButton(
                    label: actionConfig.displayName,
                    includePromptArrow: true,
                    topIcon: _iconForAction(actionConfig.id),
                    isActive: isExecutingThis,
                    onPressed: () {
                      ref
                          .read(settingsProvider.notifier)
                          .triggerKeystrokeFeedback();
                      ref
                          .read(gameStateProvider.notifier)
                          .executePluginAction(actionConfig);
                    },
                  ),
                ),
              );
            }).toList(),
          ));
    });
  }
}
