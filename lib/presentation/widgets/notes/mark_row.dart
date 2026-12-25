import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wisdom_shared/wisdom_shared.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../providers/breadcrumb_provider.dart';
import '../../providers/deep_link_provider.dart';
import '../../providers/navigator_visibility_provider.dart';
import '../../providers/search_mode_provider.dart';
import '../../utils/relative_time.dart';
import '../common/remove_icon_button.dart';
import '../common/search_link_button.dart';

/// A row of the Notes page: a marked text's name with the tab's [actions]
/// after it, then its path and when it was marked. Tapping it opens the text.
///
/// Build it only once the tree has loaded: a text the tree doesn't have shows
/// its key, and doesn't open.
class MarkRow extends ConsumerWidget {
  /// So a row's text starts under its tab's label.
  static const double _sidePadding = 20;

  final String nodeKey;
  final DateTime markedAt;
  final List<Widget> actions;

  const MarkRow({
    super.key,
    required this.nodeKey,
    required this.markedAt,
    required this.actions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typography = context.typography;
    final names = [
      for (final segment in ref.watch(nodePathProvider(nodeKey)))
        segment.displayName,
    ];
    final isKnown = names.isNotEmpty;
    // The last name is the text's own.
    final name = isKnown ? names.removeLast() : nodeKey;

    return ListTile(
      contentPadding: const EdgeInsetsDirectional.only(
        start: _sidePadding,
        // The last action has padding of its own.
        end: _sidePadding - SearchLinkButton.padding,
        bottom: 8,
      ),
      // The actions share the name's line, not the row's end, so on a phone
      // the path below has the whole width.
      title: Row(
        spacing: ResponsiveUtils.isMobile(context) ? 0 : 8,
        children: [
          Expanded(
            // Keeps a two-line name off the path below; beside a one-line name
            // the taller buttons already do.
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                name,
                style: typography.resultTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          ...actions,
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (names.isNotEmpty) ...[
            Text(
              names.join(breadcrumbSeparator),
              style: typography.resultSubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
          ],
          Text(
            relativeTime(context, markedAt),
            style: typography.menuSectionLabel,
          ),
        ],
      ),
      onTap: isKnown ? () => _open(context, ref) : null,
    );
  }

  /// Opens the text, then closes what would cover it in the Reader, as a tapped
  /// search result does: results left open and, on a phone, the tree.
  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final isMobile = ResponsiveUtils.isMobile(context);
    final opened = await ref.read(openTipitakaLinkProvider)(
      TipitakaLink(nodeKey: nodeKey),
      isPortraitMode: ResponsiveUtils.shouldDefaultToSingleColumn(context),
    );
    if (!opened || !context.mounted) return;
    ref.read(closeSearchProvider)();
    if (isMobile) ref.read(navigatorVisibleProvider.notifier).state = false;
  }
}

/// *Mark as read*: an outlined button, or the reader menu's *Read* icon on a
/// phone.
class MarkAsReadButton extends StatelessWidget {
  final VoidCallback onPressed;

  const MarkAsReadButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).markAsRead;
    if (!ResponsiveUtils.isMobile(context)) {
      return OutlinedButton(
        onPressed: onPressed,
        // The size of the grey text beside it, at every font size.
        style: OutlinedButton.styleFrom(
          textStyle: context.typography.actionLabel,
        ),
        child: Text(label),
      );
    }
    return IconButton(
      icon: const Icon(Icons.check_circle_outline, size: 20),
      // The outlined button's colour: this is the row's main action.
      color: Theme.of(context).colorScheme.primary,
      visualDensity: RemoveIconButton.density,
      tooltip: label,
      onPressed: onPressed,
    );
  }
}

/// Takes the row's text off its list: grey text, or a small ✕ on a phone,
/// where [tooltip] says which list.
class RemoveMarkButton extends StatelessWidget {
  final String label;
  final String tooltip;
  final VoidCallback onPressed;

  const RemoveMarkButton({
    super.key,
    required this.label,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => ResponsiveUtils.isMobile(context)
      ? RemoveIconButton(tooltip: tooltip, onPressed: onPressed)
      : SearchLinkButton(label: label, onPressed: onPressed);
}
