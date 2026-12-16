import 'package:flutter/material.dart';
import '../theme/app_palette.dart';

class TerminalLogPanel extends StatelessWidget {
  final List<String> logs;
  final double height;

  const TerminalLogPanel({
    super.key,
    required this.logs,
    this.height = 68.0,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: palette.background,
        border: Border.all(color: palette.foreground, width: 1.2),
      ),
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: logs.length,
        itemBuilder: (context, index) {
          final line = logs[index];
          final formatted = line.startsWith('>') ? line : '> $line';
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 1.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 2.5,
                  height: 14,
                  margin: const EdgeInsets.only(right: 6, top: 2),
                  color: palette.foreground,
                ),
                Expanded(
                  child: Text(
                    formatted,
                    style: TextStyle(
                      fontFamily: 'VT323',
                      fontSize: 15,
                      color: palette.foreground,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
