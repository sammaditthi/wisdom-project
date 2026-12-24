import 'package:material_ui/material_ui.dart';

/// The small grey ✕ that takes one row off a list.
class RemoveIconButton extends StatelessWidget {
  static const double iconSize = 18;
  static const density = VisualDensity.compact;

  final String tooltip;
  final VoidCallback onPressed;

  const RemoveIconButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.close, size: iconSize),
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      visualDensity: density,
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }
}
