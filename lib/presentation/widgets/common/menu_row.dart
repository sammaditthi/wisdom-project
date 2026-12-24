import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_menu_theme.dart';
import '../../../core/theme/app_typography.dart';

/// A menu row: a glyph and a one-line label, with an optional [note] under it
/// in small grey text. With [selected] set, the row is a choice, tinted, bold
/// and ticked when true: one of a set, or on or off by itself when [exclusive]
/// is false.
class MenuRow extends StatelessWidget {
  final Widget icon;
  final String label;
  final String? note;
  final VoidCallback onSelected;
  final bool? selected;
  final bool exclusive;

  const MenuRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onSelected,
    this.note,
    this.selected,
    this.exclusive = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final typography = context.typography;
    final rowStyle = typography.listRowTitle;
    final isSelected = selected ?? false;

    return MenuItemButton(
      onPressed: onSelected,
      style: isSelected
          ? MenuItemButton.styleFrom(
              backgroundColor: AppMenuTheme.selectedRowColor(colorScheme),
            )
          : null,
      // Lines up glyphs of different widths (icons, letters).
      leadingIcon: SizedBox(width: 24, child: Center(child: icon)),
      trailingIcon: isSelected
          ? Icon(Icons.check, size: 18, color: colorScheme.onPrimaryContainer)
          : null,
      // Read out as a radio button, or as a checkbox when not exclusive.
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: selected == null ? null : exclusive,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: isSelected
                  ? rowStyle.copyWith(fontWeight: FontWeight.w600)
                  : rowStyle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (note != null)
              Text(
                note!,
                // The menu's grey hint style at the app's smallest size.
                style: typography.menuSectionLabel.copyWith(
                  fontSize: typography.countBadge.fontSize,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}
