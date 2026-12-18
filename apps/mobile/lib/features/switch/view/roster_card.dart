import 'package:flutter/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/retro_button.dart';
import '../../../models/kaiju_state.dart';
import '../../shared/terminal_sections.dart';

class RosterCard extends StatelessWidget {
  const RosterCard(
      {super.key,
      required this.kaiju,
      required this.isActive,
      required this.onDeploy,
      this.onOpenEvoMgr});
  final KaijuInstance kaiju;
  final bool isActive;
  final VoidCallback onDeploy;
  final VoidCallback? onOpenEvoMgr;
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SpecimenCard(
      highlighted: isActive,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isActive
                ? '* ACTIVE SPECIMEN IN HABITAT'
                : 'STANDBY SPECIMEN (0.1X DECAY)',
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 15,
              color: isActive ? palette.accent : palette.foreground,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'NAME: ${kaiju.nickname}    TYPE: ${kaiju.kaijuType.toUpperCase()}',
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: palette.foreground,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'SATUR: ${kaiju.hunger}%   ENERGY: ${kaiju.energy}%   JOY: ${kaiju.happiness}%',
            style: TextStyle(
              fontFamily: 'VT323',
              fontSize: 16,
              color: palette.foreground,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: RetroButton(
                  label: isActive ? '* DEPLOYED' : 'DEPLOY_TO_ROOM',
                  includePromptArrow: !isActive,
                  isActive: isActive,
                  disabled: isActive,
                  onPressed: onDeploy,
                ),
              ),
              const SizedBox(width: 8),
              RetroButton(
                label: 'EVO_MGR',
                onPressed: onOpenEvoMgr,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
