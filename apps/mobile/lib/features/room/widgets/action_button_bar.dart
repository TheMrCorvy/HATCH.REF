import '../../../models/care_outcome.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/retro_button.dart';
import '../logic/room_actions.dart';

class DynamicActionButtonBar extends ConsumerWidget {
  const DynamicActionButtonBar({super.key});

  Future<void> _run(Future<CareOutcome> Function() execute) async {
    try {
      // The notifier owns the terminal log for both success and rejection.
      await execute();
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'room actions',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(roomActionsProvider);
    if (actions.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth =
            (constraints.maxWidth / actions.length)
                .clamp(92.0, double.infinity)
                .toDouble();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final action in actions)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: buttonWidth),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: RetroButton(
                        label: action.label,
                        leadingIcon: action.icon,
                        isActive: action.active,
                        onPressed:
                            action.execute == null
                                ? null
                                : () => _run(action.execute!),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
