import 'package:flutter/material.dart';
import '../../../core/sprite_engine/kaiju_definition.dart';
import '../../../core/theme/app_palette.dart';
import '../../shared/terminal_sections.dart';

class CatalogItemCard extends StatelessWidget {
  const CatalogItemCard(
      {super.key,
      required this.item,
      required this.isSelected,
      required this.onSelect});
  final KaijuDefinition item;
  final bool isSelected;
  final VoidCallback onSelect;
  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return GestureDetector(
        onTap: onSelect,
        child: SpecimenCard(
          highlighted: isSelected,
          highlightWidth: 2.5,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ID: ${item.itemId.toUpperCase()}  "${item.displayName}"',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: palette.foreground,
                      ),
                    ),
                    Text(
                      'STATUS: AVAILABLE // AUTO-DESIGNATION',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'VT323',
                        fontSize: 14,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                color: palette.foreground,
                child: Text(
                  'CR: ${item.priceCredits}',
                  style: TextStyle(
                    fontFamily: 'VT323',
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: palette.background,
                  ),
                ),
              ),
            ],
          ),
        ));
  }
}
