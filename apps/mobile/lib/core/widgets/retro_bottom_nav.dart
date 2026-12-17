import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class RetroBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onIndexChanged;

  const RetroBottomNav({
    super.key,
    required this.currentIndex,
    required this.onIndexChanged,
  });

  static const List<String> tabs = [
    '01:ROOM',
    '02:SHOP',
    '03:SWAP',
    '04:CONF',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(
          top: BorderSide(color: palette.foreground, width: 1.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(tabs.length, (i) {
          final isSelected = currentIndex == i;
          final label = tabs[i];

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onIndexChanged(i),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
              color: isSelected ? palette.foreground : Colors.transparent,
              child: Text(
                '[$label]',
                style: TextStyle(
                  fontFamily: 'VT323',
                  fontSize: 17,
                  color: isSelected ? palette.background : palette.foreground,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
