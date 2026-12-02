import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/reader/reader_unit.dart';
import '../../../domain/entities/search/grouped_fts_match.dart';
import '../../../domain/entities/search/search_result_type.dart';
import '../../../domain/entities/search/search_result.dart';
import '../../providers/reader_unit_provider.dart';
import '../../providers/reference_search_provider.dart';
import '../../providers/search_provider.dart';
import '../../providers/search_results_focus_provider.dart';
import '../../providers/search_state.dart';
import '../../utils/search_result_labels.dart';
import '../common/mouse_drag_scroll.dart';
import '../common/status_message_view.dart';
import '../dictionary/dictionary_filter_chips.dart';
import '../dictionary/refine_dictionary_dialog.dart';
import 'dictionary_search_result_tile.dart';
import 'grouped_fts_tile.dart';
import 'match_options_menu.dart';
import 'result_badge.dart';
import 'scope_filter_chips.dart';
import 'search_link_button.dart';
import 'search_result_tile.dart';
import 'search_section_header.dart';
import 'search_traversal_policy.dart';

/// Slide-out panel for displaying full search results
/// Used as a side panel on desktop and full-screen overlay on mobile
class SearchResultsPanel extends ConsumerWidget {
  /// Callback when a search result is tapped
  final void Function(SearchResult result)? onResultTap;

  const SearchResultsPanel({super.key, this.onResultTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Only what the tab bar shows; the open tab gets these from here too and
    // selects the rest itself.
    final selectedResultType = ref.watch(
      searchStateProvider.select((s) => s.selectedResultType),
    );
    final countByResultType = ref.watch(
      searchStateProvider.select((s) => s.countByResultType),
    );
    // Which sutta each FTS row belongs to — null until the tree loads, and the
    // stored key stands in until it does.
    final resolver = ref.watch(readerUnitResolverProvider).value;
    // A shown jump row is a result, so no tab says "no results" under it.
    final reference = ref.watch(referenceSearchResultProvider);
    final hasJumpRow = reference != null;

    // Tab walks the panel as it shows: chips, tabs, then results, before it
    // moves on. The results are one block in that order, placed where the
    // list shows, so rows scrolled up out of view don't come before the
    // chips. The results sit in the node ↓ looks in, the whole panel in the
    // node Tab looks in and closing search releases focus from
    // (keyboard-shortcuts-sheet.md, Go to results).
    return Material(
      color: theme.colorScheme.surface,
      child: Focus(
        focusNode: ref.watch(searchPanelFocusNodeProvider),
        child: FocusTraversalGroup(
          policy: searchTraversalPolicy(),
          child: Column(
            children: [
              // Header with the match options and filter chips
              const _PanelHeader(),
              // Category tabs
              _SearchResultsTabBar(
                selectedResultType: selectedResultType,
                countByResultType: countByResultType,
                onResultTypeSelected: (type) => ref
                    .read(searchStateProvider.notifier)
                    .selectResultType(type),
              ),
              Expanded(
                child: FocusTraversalGroup(
                  policy: searchTraversalPolicy(),
                  child: Focus(
                    focusNode: ref.watch(searchResultsFocusNodeProvider),
                    child: Column(
                      children: [
                        // Pinned canonical-reference jump (e.g. "SN 15.3" →
                        // open that sutta). In-memory lookup, so it appears
                        // instantly above the FTS results, independent of the
                        // active tab or whether FTS has finished loading.
                        if (reference != null)
                          _ReferenceResultTile(
                            result: reference,
                            onTap: () => onResultTap?.call(reference),
                          ),
                        // Results list - different view for "All" tab vs
                        // specific category
                        Expanded(
                          child:
                              selectedResultType == SearchResultType.topResults
                              ? _TopResultsTab(
                                  countByResultType: countByResultType,
                                  resolver: resolver,
                                  hasJumpRow: hasJumpRow,
                                  onResultTap: onResultTap,
                                )
                              : _ResultTypeTab(
                                  resultType: selectedResultType,
                                  totalCount:
                                      countByResultType[selectedResultType],
                                  resolver: resolver,
                                  hasJumpRow: hasJumpRow,
                                  onResultTap: onResultTap,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The "All" tab: the first few results of each category, under its header.
class _TopResultsTab extends ConsumerWidget {
  const _TopResultsTab({
    required this.countByResultType,
    required this.resolver,
    required this.hasJumpRow,
    this.onResultTap,
  });

  final Map<SearchResultType, int> countByResultType;
  final ReaderUnitResolver? resolver;
  final bool hasJumpRow;
  final void Function(SearchResult result)? onResultTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(searchStateProvider.select((s) => s.isLoading));
    final topResults = ref.watch(
      searchStateProvider.select((s) => s.groupedResults),
    );
    final highlight = ref.watch(searchStateProvider.select(_highlightOf));
    final l10n = AppLocalizations.of(context);

    // Loading state
    if (isLoading) {
      return const StatusMessageView(variant: StatusVariant.loading);
    }

    // Search failed - same message as the other tabs
    if (topResults case AsyncError(:final error)) {
      return _SearchErrorView(error);
    }

    // Invalid query - didn't search
    final categorizedResults = topResults.value;
    if (categorizedResults == null) {
      return StatusMessageView(
        variant: StatusVariant.invalid,
        title: l10n.statusInvalidQuery,
      );
    }

    // Valid query - searched but no results
    if (categorizedResults.isEmpty) {
      if (hasJumpRow) return const SizedBox.shrink();
      return StatusMessageView(
        variant: StatusVariant.empty,
        title: l10n.noResultsFound,
      );
    }

    // One badge decision for the whole tab. Dictionary tiles always keep theirs.
    final showEditionBadge = _hasMixedEditions(
      categorizedResults.resultsByType.entries
          .where((entry) => entry.key != SearchResultType.definition)
          .expand((entry) => entry.value),
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...categorizedResults.categoriesWithResults
              .where((resultType) => resultType != SearchResultType.topResults)
              .map((resultType) {
                final results = categorizedResults.getResultsByType(resultType);
                final count = countByResultType[resultType];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SearchSectionHeader(
                      label: searchResultTypeLabel(resultType, l10n),
                      // Hidden until counts load, and when the section shows them all.
                      action: count != null && count > results.length
                          ? SearchLinkButton(
                              onPressed: () => ref
                                  .read(searchStateProvider.notifier)
                                  .selectResultType(resultType),
                              icon: Icons.arrow_forward,
                              label: l10n.seeAll,
                            )
                          : null,
                    ),
                    ..._resultRows(
                      resultType,
                      results,
                      highlight: highlight,
                      resolver: resolver,
                      showEditionBadge: showEditionBadge,
                      onResultTap: onResultTap,
                    ),
                  ],
                );
              }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// A single category's tab (Titles, Full text, Definitions): every loaded
/// result, with a footer when the list is cut short.
class _ResultTypeTab extends ConsumerWidget {
  const _ResultTypeTab({
    required this.resultType,
    required this.totalCount,
    required this.resolver,
    required this.hasJumpRow,
    this.onResultTap,
  });

  final SearchResultType resultType;
  final int? totalCount;
  final ReaderUnitResolver? resolver;
  final bool hasJumpRow;
  final void Function(SearchResult result)? onResultTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullResults = ref.watch(
      searchStateProvider.select((s) => s.fullResults),
    );
    final highlight = ref.watch(searchStateProvider.select(_highlightOf));

    return fullResults.when(
      loading: () => const StatusMessageView(variant: StatusVariant.loading),
      error: (error, stack) => _SearchErrorView(error),
      data: (results) {
        final l10n = AppLocalizations.of(context);
        // Invalid query - didn't search
        if (results == null) {
          return StatusMessageView(
            variant: StatusVariant.invalid,
            title: l10n.statusInvalidQuery,
          );
        }
        // Valid query - no results
        if (results.isEmpty) {
          if (hasJumpRow) return const SizedBox.shrink();
          return StatusMessageView(
            variant: StatusVariant.empty,
            title: l10n.statusNoResultsForCategory(
              searchResultTypeLabel(resultType, l10n).toLowerCase(),
            ),
          );
        }

        // Titles and full text drop the edition badge when it tells no rows
        // apart; the divider then starts where the text does. Definitions
        // always keep their dictionary badge.
        final isDefinition = resultType == SearchResultType.definition;
        final showEditionBadge = !isDefinition && _hasMixedEditions(results);
        final dividerIndent = ResultBadge.textStart(
          context,
          isDefinition || showEditionBadge,
        );

        final rows = _resultRows(
          resultType,
          results,
          highlight: highlight,
          resolver: resolver,
          showEditionBadge: showEditionBadge,
          onResultTap: onResultTap,
        );
        // 0 while counts load, so no footer until they do.
        final total = totalCount ?? 0;
        final hasMoreResults = total > results.length;

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          // One more row for the footer when the list is cut short.
          itemCount: hasMoreResults ? rows.length + 1 : rows.length,
          separatorBuilder: (context, index) => Divider(
            height: 1,
            indent: dividerIndent,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          itemBuilder: (context, index) => index == rows.length
              ? _TruncationFooter(shown: results.length, total: total)
              : rows[index],
        );
      },
    );
  }
}

/// What a row highlights: the query and how it matched. A record compares
/// field by field, so a `select` of it rebuilds only when one of them changes.
typedef _Highlight = ({String query, bool isPhrase, bool isExact});

_Highlight _highlightOf(SearchState s) => (
  query: s.effectiveQueryText,
  isPhrase: s.isPhraseSearch,
  isExact: s.isExactMatch,
);

/// The rows for one category, for both tabs: full text grouped by sutta,
/// definitions as dictionary tiles, everything else as plain result tiles.
List<Widget> _resultRows(
  SearchResultType resultType,
  List<SearchResult> results, {
  required _Highlight highlight,
  required ReaderUnitResolver? resolver,
  required bool showEditionBadge,
  required void Function(SearchResult result)? onResultTap,
}) {
  return switch (resultType) {
    SearchResultType.fullText => [
      for (final group in GroupedFTSMatch.fromSearchResults(
        results,
        resolver: resolver,
      ))
        GroupedFTSTile(
          group: group,
          effectiveQuery: highlight.query,
          isPhraseSearch: highlight.isPhrase,
          isExactMatch: highlight.isExact,
          showEditionBadge: showEditionBadge,
          onResultTap: onResultTap,
        ),
    ],
    SearchResultType.definition => [
      for (final result in results) DictionarySearchResultTile(result: result),
    ],
    _ => [
      for (final result in results)
        SearchResultTile(
          searchResult: result,
          effectiveQuery: highlight.query,
          isPhraseSearch: highlight.isPhrase,
          isExactMatch: highlight.isExact,
          showEditionBadge: showEditionBadge,
          onTap: () => onResultTap?.call(result),
        ),
    ],
  };
}

/// A failed search, for every tab.
class _SearchErrorView extends StatelessWidget {
  const _SearchErrorView(this.error);

  final Object error;

  @override
  Widget build(BuildContext context) {
    // Decide between offline (server unreachable) and generic error.
    // statusVariantForError unwraps Failure and inspects the inner cause.
    // No Retry button: on web the user can refresh the page; on mobile
    // assets are bundled, so a retry can't fix an inherent failure.
    final variant = statusVariantForError(error);
    final l10n = AppLocalizations.of(context);
    return StatusMessageView(
      variant: variant,
      title: variant == StatusVariant.offline
          ? l10n.statusOfflineTitle
          : l10n.errorLoadingSearch,
      description: variant == StatusVariant.offline
          ? l10n.statusOfflineDescription
          : l10n.statusErrorDescription,
    );
  }
}

/// "Viewing X out of Y results" under a list that shows fewer than it found.
class _TruncationFooter extends StatelessWidget {
  const _TruncationFooter({required this.shown, required this.total});

  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) {
    final divider = Expanded(
      child: Divider(
        color: Theme.of(context).colorScheme.outlineVariant,
        thickness: 1,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Row(
        children: [
          divider,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              AppLocalizations.of(context).viewingResults(shown, total),
              style: context.typography.resultSubtitle,
            ),
          ),
          divider,
        ],
      ),
    );
  }
}

/// True when [results] come from two or more editions, so the edition badge
/// tells rows apart. Stops at the first difference.
bool _hasMixedEditions(Iterable<SearchResult> results) {
  String? first;
  for (final result in results) {
    first ??= result.editionId;
    if (result.editionId != first) return true;
  }
  return false;
}

/// The panel's top row: the match options button, then the filter chips
/// (dictionary chips on the Definitions tab, scope chips elsewhere). They
/// scroll together. The search field's back arrow closes the panel.
class _PanelHeader extends ConsumerWidget {
  const _PanelHeader();

  /// Scrolls with the chips, ahead of them.
  static const _leading = [MatchOptionsButton(), _ChipDivider()];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDefinitionTab = ref.watch(
      searchStateProvider.select(
        (s) => s.selectedResultType == SearchResultType.definition,
      ),
    );
    final selectedDictionaryIds = ref.watch(
      searchStateProvider.select((s) => s.selectedDictionaryIds),
    );

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: isDefinitionTab
                ? DictionaryFilterChips(
                    leading: _leading,
                    selectedDictionaryIds: selectedDictionaryIds,
                    onToggleKeys: (keys) => ref
                        .read(searchStateProvider.notifier)
                        .toggleDictionaryKeys(keys),
                    onSelectAll: () => ref
                        .read(searchStateProvider.notifier)
                        .selectAllDictionaries(),
                    onRefineTap: () => RefineDictionaryDialog.show(
                      context,
                      selectedIds: selectedDictionaryIds,
                      onFilterChanged: (ids) => ref
                          .read(searchStateProvider.notifier)
                          .setDictionaryFilter(ids),
                    ),
                  )
                : const ScopeFilterChips(leading: _leading),
          ),
        ],
      ),
    );
  }
}

/// Thin upright line between the match button and the chips.
class _ChipDivider extends StatelessWidget {
  const _ChipDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: VerticalDivider(
        width: 1,
        thickness: 1,
        color: Theme.of(context).colorScheme.outline,
      ),
    );
  }
}

/// The result tabs, in order. [SearchResultType.reference] is never a tab.
const _tabTypes = [
  SearchResultType.topResults,
  SearchResultType.title,
  SearchResultType.fullText,
  SearchResultType.definition,
];

/// Category tabs, sized to their labels, each with a count but Top results.
/// A tab with no results looks like the others: its "0" badge says so.
class _SearchResultsTabBar extends StatefulWidget {
  final SearchResultType selectedResultType;
  final Map<SearchResultType, int> countByResultType;
  final void Function(SearchResultType) onResultTypeSelected;

  const _SearchResultsTabBar({
    required this.selectedResultType,
    required this.onResultTypeSelected,
    required this.countByResultType,
  });

  @override
  State<_SearchResultsTabBar> createState() => _SearchResultsTabBarState();
}

class _SearchResultsTabBarState extends State<_SearchResultsTabBar>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(
      length: _tabTypes.length,
      vsync: this,
      initialIndex: _tabTypes.indexOf(widget.selectedResultType),
    );
  }

  @override
  void didUpdateWidget(covariant _SearchResultsTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "See all" changes the tab from outside the bar.
    final index = _tabTypes.indexOf(widget.selectedResultType);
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
        onTap: (index) => widget.onResultTypeSelected(_tabTypes[index]),
        tabs: [
          for (final resultType in _tabTypes) _buildTab(context, resultType),
        ],
      ),
    );
  }

  Tab _buildTab(BuildContext context, SearchResultType resultType) {
    final theme = Theme.of(context);
    final typography = context.typography;
    final isSelected = resultType == widget.selectedResultType;
    // Null while counts load: no badge.
    final count = widget.countByResultType[resultType];
    final label = searchResultTypeLabel(
      resultType,
      AppLocalizations.of(context),
    );

    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: typography
                .tabLabelFor(label, active: isSelected)
                .copyWith(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
          ),
          if (resultType != SearchResultType.topResults && count != null)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: _CountBadge(count: count),
            ),
        ],
      ),
    );
  }
}

/// Pill-shaped badge showing result count for tab headers
class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Format: 0, 56, or 100+
    final displayText = count > 100 ? '100+' : count.toString();
    final style = context.typography.countBadge;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      // An invisible "100+" keeps every badge at the widest width, so the
      // tabs don't slide sideways as counts change while typing.
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: 0, child: Text('100+', style: style)),
          Text(displayText, style: style),
        ],
      ),
    );
  }
}

/// Distinct tile for a canonical-reference jump: a "SN 15.3" badge plus the
/// resolved sutta's name + path (re-derived from `nodeKey`, so it follows the
/// Content Language like every other result), and a jump affordance. Tapping
/// reuses the standard [onResultTap] open-in-tab path.
class _ReferenceResultTile extends ConsumerWidget {
  final SearchResult result;
  final VoidCallback? onTap;

  const _ReferenceResultTile({required this.result, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final typography = context.typography;
    final labels = searchResultLabels(ref, result);

    return Material(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.22),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            result.title, // the display reference, e.g. "SN 15.3"
            style: typography.badgeLabel.copyWith(
              color: theme.colorScheme.onPrimary,
            ),
          ),
        ),
        title: Text(
          labels.title,
          style: typography.resultTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: labels.path.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  labels.path,
                  style: typography.resultSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
        trailing: Icon(
          Icons.arrow_forward,
          size: 18,
          color: theme.colorScheme.onPrimaryContainer,
        ),
        onTap: onTap,
      ),
    );
  }
}
