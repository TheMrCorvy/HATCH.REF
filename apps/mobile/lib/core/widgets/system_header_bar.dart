import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class SystemHeaderBar extends StatelessWidget {
  const SystemHeaderBar({
    super.key,
    required this.credits,
    this.showPid = false,
  });
  final int credits;
  final bool showPid;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(color: AppPalette.of(context).foreground),
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (showPid) const _Pid(),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Credits: $credits',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Pid extends StatelessWidget {
  const _Pid();

  @override
  Widget build(BuildContext context) => Text(
    'PID: 8832',
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.bodySmall,
  );
}

class SystemFooterBar extends StatelessWidget {
  const SystemFooterBar({super.key});

  @override
  Widget build(BuildContext context) =>
      const Padding(padding: EdgeInsets.only(bottom: 6), child: _Pid());
}
