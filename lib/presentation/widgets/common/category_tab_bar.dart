import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_typography.dart';
import 'mouse_drag_scroll.dart';

/// A page's categories as tabs, sized to their labels: the search results' and
/// the Notes page's. [selectedIndex] can change from outside the bar too.
class CategoryTabBar extends StatefulWidget {
  final List<CategoryTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const CategoryTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  State<CategoryTabBar> createState() => _CategoryTabBarState();
}

/// A tab's label, and an optional [badge] after it.
typedef CategoryTab = ({String label, Widget? badge});

class _CategoryTabBarState extends State<CategoryTabBar>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(
      length: widget.tabs.length,
      vsync: this,
      initialIndex: widget.selectedIndex,
    );
  }

  @override
  void didUpdateWidget(covariant CategoryTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final index = widget.selectedIndex;
    if (index != _controller.index) _controller.animateTo(index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // In a narrow panel the tabs don't fit, so a mouse can drag them too.
    return MouseDragScroll(
      child: TabBar(
        controller: _controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        // Ends as it starts, so the last tab is clear of the edge.
        padding: const EdgeInsets.symmetric(horizontal: 8),
        labelPadding: const EdgeInsets.symmetric(horizontal: 12),
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
        // Keep the divider: with dividerHeight 0, a scrollable TabBar shrinks
        // to its tabs and sits in the middle of a wide panel.
        dividerColor: theme.colorScheme.outlineVariant,
        dividerHeight: 1,
        onTap: widget.onSelected,
        tabs: [
          for (final (index, tab) in widget.tabs.indexed)
            _buildTab(context, tab, isSelected: index == widget.selectedIndex),
        ],
      ),
    );
  }

  Tab _buildTab(
    BuildContext context,
    CategoryTab tab, {
    required bool isSelected,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final (:label, :badge) = tab;

    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.typography
                .tabLabelFor(label, active: isSelected)
                .copyWith(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
          ),
          if (badge != null)
            Padding(padding: const EdgeInsets.only(left: 6), child: badge),
        ],
      ),
    );
  }
}
