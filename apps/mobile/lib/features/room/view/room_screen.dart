import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/camera_reticle_overlay.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../core/widgets/terminal_progress_bar.dart';
import '../logic/room_scene.dart';
import '../widgets/room_viewport.dart';
import '../widgets/action_button_bar.dart';

class RoomScreen extends ConsumerWidget {
  const RoomScreen({super.key, required this.onOpenShopRequested});
  final VoidCallback onOpenShopRequested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scene = ref.watch(roomSceneProvider);
    if (scene == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: CameraReticleOverlay(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Your room is empty.'),
                  const SizedBox(height: 12),
                  RetroButton(
                    label: 'Visit shop',
                    isInverted: true,
                    onPressed: onOpenShopRequested,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final kaiju = scene.kaiju;
    final room = Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Expanded(
                child: VitalMeterCard(label: 'Energy', value: kaiju.energy),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: VitalMeterCard(label: 'Fullness', value: kaiju.hunger),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: VitalMeterCard(label: 'Joy', value: kaiju.happiness),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: RoomViewport(scene: scene),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 5),
          child: DynamicActionButtonBar(),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (_, constraints) {
        const minRoomHeight = 250.0;
        if (constraints.maxHeight >= minRoomHeight) return room;
        return SingleChildScrollView(
          child: SizedBox(height: minRoomHeight, child: room),
        );
      },
    );
  }
}
