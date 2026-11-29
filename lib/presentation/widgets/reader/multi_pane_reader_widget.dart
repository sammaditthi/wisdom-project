import 'dart:async';

import 'package:flutter/gestures.dart' show computeHitSlop, kPrimaryButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wisdom_shared/wisdom_shared.dart' show beautifyPaliText;

import '../../../core/localization/l10n/app_localizations.dart';
import '../../models/reader_layout.dart';
import '../../models/in_page_search_state.dart';
import '../../../domain/entities/navigation/tipitaka_tree_node.dart';
import '../../../domain/entities/reader/document_slice.dart';
import '../../../domain/entities/reader/reader_unit.dart';
import '../../providers/app_section_provider.dart';
import '../../providers/content_language_provider.dart'
    show effectiveContentLanguageProvider;
import '../../providers/document_provider.dart';
import '../../providers/reader_keyboard_bridge_provider.dart';
import '../../providers/dictionary_provider.dart'
    show
        selectedDictionaryWordProvider,
        dictionaryHighlightProvider,
        hasActiveSelectionProvider;
import '../../providers/in_page_search_provider.dart';
import '../../providers/pali_letter_options_provider.dart';
import '../../providers/tab_provider.dart'
    show
        activeTabIndexProvider,
        activeTabProvider,
        tabsProvider,
        activeReaderLayoutProvider,
        activeNodeKeyProvider;
import '../../providers/navigate_to_sutta_provider.dart'
    show navigateToSuttaProvider;
import '../../providers/reader_unit_provider.dart'
    show ReaderStep, neighbourLeafProvider;
import '../../providers/fts_highlight_provider.dart';
import '../../providers/reader_scroll_provider.dart';
import 'entry_key_registry.dart';
import 'single_column_pane.dart';
import 'dual_column_pane.dart';
import 'stacked_pane.dart';
import 'reader_selection_handler.dart';
import 'in_page_search_bar.dart';
import 'reader_action_buttons.dart';
import 'reader_step_footer.dart';
import 'reader_step_target.dart';
import 'toolbar_auto_hide.dart';
import '../dictionary/dictionary_bottom_sheet.dart';
import '../common/app_emblem.dart';
import '../common/status_message_view.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../utils/content_text_formatter.dart';

class MultiPaneReaderWidget extends ConsumerStatefulWidget {
  const MultiPaneReaderWidget({super.key});

  @override
  ConsumerState<MultiPaneReaderWidget> createState() =>
      _MultiPaneReaderWidgetState();
}

class _MultiPaneReaderWidgetState extends ConsumerState<MultiPaneReaderWidget>
    with ReaderSelectionHandler<MultiPaneReaderWidget>
    implements ReaderKeyboardHandle {
  /// Where this reader lets the sutta and scroll shortcuts reach it.
  late final ReaderKeyboardBridge _keyboardBridge;

  /// Wraps the text, so the scroll keys can tell focus is in the reader.
  final FocusNode _textFocus = FocusNode(
    debugLabel: 'Reader text',
    canRequestFocus: false,
    skipTraversal: true,
  );

  // Single scroll controller for all modes. Each new scroll view (a tab
  // switch, a layout switch, a unit that just loaded) starts at the active
  // tab's saved offset, so its first frame is already where that tab was left.
  late final ScrollController _scrollController = _TabScrollController(
    () => ref.read(activeTabProvider)?.scrollOffset ?? 0,
  );

  // Registry for entry-level GlobalKeys used to sync scroll position
  // across layout switches AND to drive in-page-search scroll-to-match.
  // Shared with all pane widgets.
  final EntryKeyRegistry _entryKeyRegistry = EntryKeyRegistry();

  // Whether the reader is more than a screen into the unit, where the toolbar
  // offers Go to beginning. A screen rather than the toolbar's top zone: on a
  // scroll down the toolbar has faded out before the button joins it, and
  // nearer the top it isn't needed.
  // Updated in _onScroll; only calls setState when the value actually changes.
  bool _isScrolledDown = false;

  final ToolbarAutoHide _toolbarAutoHide = ToolbarAutoHide();

  // The scroll view the reader is scrolling, if any. Its context rather than
  // a flag, so a view swapped out mid-fling can't pass the user's scroll on
  // to the next view's restore.
  BuildContext? _userScrollContext;

  // True from a tab switch until the frame after it. The layout and
  // search-match listeners then see the other tab's values, not a change, and
  // leave the scroll position to the restore.
  bool _switchingTabs = false;

  // Debounces scroll-position writes into the active tab so a fast scroll
  // doesn't push hundreds of state mutations through Riverpod / disk.
  Timer? _scrollSaveDebounce;
  static const _scrollSaveDelay = Duration(milliseconds: 400);

  // When true, _onScroll skips the debounced auto-save. Toggled around
  // programmatic jumpTo() calls during scroll restoration so a jump clamped
  // to a still-estimated extent can't overwrite the genuinely saved offset.
  bool _suppressScrollSave = false;

  // Bound on *stalled* restoration retries — see [_restoreScrollWithRetry].
  // Frames that grow the scroll extent are progress and cost nothing; this
  // only limits how long we keep re-jumping at an offset nothing is moving
  // toward (content shrunk, etc.).
  static const _restoreMaxRetries = 30;

  // True while [_anchorAt] jumps: that jump measures the old content, so
  // [_onScroll] leaves the scroll state to the sync after the new layout.
  bool _anchoring = false;

  // The pointer and position of a primary press on the page, while it may
  // still be a tap — see [_clearOnTap].
  int? _tapPointer;
  Offset? _tapDownPosition;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _keyboardBridge = ref.read(readerKeyboardBridgeProvider)..attach(this);
  }

  /// Scroll listener for scroll-position tracking.
  void _onScroll() {
    if (_scrollController.hasClients) {
      if (!_anchoring) _syncScrollState();

      // Debounced persist of scroll position into the active tab. Without
      // this, a reload while parked in a tab (no tab switch) would lose
      // the position. TabsNotifier itself coalesces writes again before
      // hitting disk.
      //
      // Skip while a programmatic restore is in flight — otherwise the
      // jumpTo we just performed (possibly clamped to a small maxExtent
      // because pages haven't laid out yet) would clobber the real saved
      // offset on disk.
      if (!_suppressScrollSave) {
        _scrollSaveDebounce?.cancel();
        _scrollSaveDebounce = Timer(_scrollSaveDelay, _saveScrollPosition);
      }
    }
  }

  /// Syncs what follows the scroll position, however it moved: a screen down
  /// or not, the toolbar's top and end rule ([ToolbarAutoHide.scrolledTo]), and
  /// the app bar's "scrolled under" tint ([readerScrolledUnderProvider]).
  ///
  /// All read `extentBefore`, never `pixels`: offset 0 is the anchor row,
  /// which can sit pages into the unit. The tint uses `extentBefore > 0`, the
  /// threshold Material 3's own detection uses. Called from [_onScroll], and
  /// explicitly after anything that changes the content but not the offset
  /// (a restore, a new anchor), which notifies no scroll listener.
  void _syncScrollState() {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final extentBefore = position.extentBefore;

    final scrolledDown = extentBefore > position.viewportDimension;
    final toolbarChanged = _toolbarAutoHide.scrolledTo(position);
    if (scrolledDown != _isScrolledDown || toolbarChanged) {
      setState(() => _isScrolledDown = scrolledDown);
    }

    final scrolledUnder = extentBefore > 0;
    final notifier = ref.read(readerScrolledUnderProvider.notifier);
    if (notifier.state != scrolledUnder) {
      notifier.state = scrolledUnder;
    }
  }

  @override
  void dispose() {
    _keyboardBridge.detach(this);
    _textFocus.dispose();
    _scrollSaveDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _entryKeyRegistry.clear();
    super.dispose();
  }

  /// Persists the current scroll offset into the active tab's
  /// [ReaderTab.scrollOffset]. TabsNotifier debounces the disk write, so
  /// calling this often is cheap.
  void _saveScrollPosition([int? index]) {
    final int activeTabIndex = index ?? ref.read(activeTabIndexProvider);
    if (activeTabIndex >= 0 && _scrollController.hasClients) {
      ref
          .read(tabsProvider.notifier)
          .updateTabScrollOffset(activeTabIndex, _scrollController.offset);
    }
  }

  /// Scrolls to the beginning of the current unit by dropping the anchor.
  ///
  /// Not a scroll: above the anchor `minScrollExtent` is only an estimate
  /// until those pages are built, so a jump to it stops short of the top.
  void _scrollToBeginning() {
    // Drops Go to beginning now, not after the post-frame sync.
    setState(() => _isScrolledDown = false);
    _anchorAt(null);
  }

  /// Feeds the reader's own scrolling to [_toolbarAutoHide]. A programmatic
  /// jump carries no user scroll direction, so it never gets this far; a key
  /// scroll is let in by [_animateAsUser].
  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification is UserScrollNotification) {
      _userScrollContext = notification.direction == ScrollDirection.idle
          ? null
          : notification.context;
    } else if (notification is ScrollEndNotification) {
      // Any scroll that stops hands the view back, a key scroll included.
      _userScrollContext = null;
    } else if (notification is ScrollUpdateNotification &&
        notification.context == _userScrollContext &&
        _toolbarAutoHide.userScrolled(
          notification.scrollDelta ?? 0,
          notification.metrics,
        )) {
      setState(() {});
    }
    return false;
  }

  /// Shows the toolbar, e.g. on opening a sutta.
  void _showToolbar() {
    if (_toolbarAutoHide.show()) setState(() {});
  }

  /// Anchors the active tab at [anchor] (null: the unit's top), with the
  /// viewport on it.
  ///
  /// Jumps to 0 here, before the rebuild, so the frame that lays out the new
  /// anchor already sits at it: nothing between the old position and the new
  /// one is ever laid out.
  void _anchorAt((int, int)? anchor) {
    ref
        .read(tabsProvider.notifier)
        .setTabAnchor(ref.read(activeTabIndexProvider), anchor);
    if (_scrollController.hasClients) {
      _anchoring = true;
      _scrollController.jumpTo(0);
      _anchoring = false;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncScrollState());
  }

  /// Navigates to a neighbouring sutta.
  /// Delegates business logic to [navigateToSuttaProvider] and
  /// handles the widget-specific concern (scroll position).
  void _navigateToSutta(TipitakaTreeNode target) {
    // The new sutta has no anchor and offset 0.
    ref.read(navigateToSuttaProvider)(target);
    // When its text is already loaded the scroll view stays, and nothing else
    // moves it or re-reads the scroll state after the new layout. The jump
    // must not measure the old layout, whose offset 0 may have pages above it.
    _anchorAt(null);
  }

  @override
  bool get hasFocus => _textFocus.hasFocus;

  @override
  bool canStep(ReaderStep step) => _neighbour(step) != null;

  @override
  void step(ReaderStep step) {
    final leaf = _neighbour(step);
    if (leaf != null) _navigateToSutta(leaf);
  }

  /// The sutta on [step]'s side of the active unit, as the toolbar reads it.
  TipitakaTreeNode? _neighbour(ReaderStep step) {
    final nodeKey = ref.read(activeNodeKeyProvider);
    return nodeKey == null
        ? null
        : ref.read(neighbourLeafProvider((nodeKey, step)));
  }

  /// Flutter's own ScrollAction numbers: a line is 50 px, a page 0.8 of the
  /// viewport. A page animates as Flutter's does; a line, see [_scrollLine].
  @override
  void scroll(AxisDirection direction, ScrollIncrementType type) {
    final sign = direction == AxisDirection.up ? -1.0 : 1.0;
    for (final position in _scrollController.positions) {
      if (type == ScrollIncrementType.line) {
        _scrollLine(position, sign * 50);
      } else {
        _animateAsUser(
          position,
          (position.pixels + sign * position.viewportDimension * 0.8).clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  /// Runs a key's scroll as the reader's own, so the toolbar follows it as it
  /// follows the wheel. `animateTo` alone reports no user scroll; its end
  /// hands the view back ([_onScrollNotification]).
  Future<void> _animateAsUser(
    ScrollPosition position,
    double target, {
    required Duration duration,
    required Curve curve,
  }) {
    final done = position.animateTo(target, duration: duration, curve: curve);
    // Already at the target: no scroll ran, so no end will come.
    if (position.isScrollingNotifier.value) {
      _userScrollContext = position.context.notificationContext;
    }
    return done;
  }

  /// Where each position's running arrow scroll is heading.
  final _lineTargets = <ScrollPosition, double>{};

  /// A held arrow repeats faster than one scroll, so each press adds to where
  /// the running one is heading while that is still ahead, with an ease-out
  /// that starts at speed: no stop-start.
  void _scrollLine(ScrollPosition position, double delta) {
    final pending = _lineTargets[position];
    final from = pending != null && (pending - position.pixels) * delta > 0
        ? pending
        : position.pixels;
    final target = (from + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    // Held at the end: already heading there. Restarting would also let the
    // old scroll's whenComplete drop the entry while this one still runs.
    if (target == pending) return;
    _lineTargets[position] = target;
    _animateAsUser(
      position,
      target,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    )
    // Finished, or cut short by a drag, the wheel or a page key.
    .whenComplete(() {
      if (_lineTargets[position] == target) _lineTargets.remove(position);
    });
  }

  /// Restores the active tab's saved offset, measured from its anchor row.
  /// Call from a post-frame callback, once the content has rebuilt.
  ///
  /// Both extents are estimates until the rows out to them are built — below
  /// the anchor and above it alike — so a saved offset past either is jumped
  /// to as far as the estimate allows and tried again next frame, by which
  /// point that jump has built more. [retriesLeft] is spent only on frames
  /// where neither extent grew, which bounds it when the offset can genuinely
  /// no longer be reached (the unit got shorter). Throughout,
  /// [_suppressScrollSave] keeps a clamped jump from overwriting the saved
  /// offset.
  void _restoreScrollWithRetry({
    int retriesLeft = _restoreMaxRetries,
    double? lastMinExtent,
    double? lastMaxExtent,
  }) {
    if (!mounted) return;
    final activeTabIndex = ref.read(activeTabIndexProvider);
    final tabs = ref.read(tabsProvider);
    if (activeTabIndex < 0 ||
        activeTabIndex >= tabs.length ||
        !_scrollController.hasClients) {
      return;
    }
    final saved = tabs[activeTabIndex].scrollOffset;
    final position = _scrollController.position;
    final minExtent = position.minScrollExtent;
    final maxExtent = position.maxScrollExtent;

    _suppressScrollSave = true;
    _scrollController.jumpTo(saved.clamp(minExtent, maxExtent));
    // A jump to where the view already is fires no notification, so
    // _onScroll won't run — sync explicitly here.
    _syncScrollState();
    // The clamped jumpTo notifies _onScroll synchronously above; clear
    // the flag on the next frame so genuine user scrolls aren't missed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _suppressScrollSave = false;
      _syncScrollState();
    });

    if ((saved > maxExtent || saved < minExtent) && retriesLeft > 0) {
      final progressed =
          lastMaxExtent == null ||
          maxExtent > lastMaxExtent ||
          minExtent < lastMinExtent!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _restoreScrollWithRetry(
          retriesLeft: progressed ? retriesLeft : retriesLeft - 1,
          lastMinExtent: minExtent,
          lastMaxExtent: maxExtent,
        );
      });
    }
  }

  /// Scrolls to the current in-page search match.
  void _scrollToCurrentMatch(InPageSearchState searchState) {
    final currentMatch = searchState.currentMatch;
    if (currentMatch == null) return;
    _revealEntry(currentMatch.pageIndex, currentMatch.entryIndex);
  }

  /// Brings the row at `(pageIndex, entryIndex)` to [alignment] of the
  /// viewport.
  ///
  /// A built row is scrolled to. One that isn't is anchored at instead: a
  /// lazy list can't know where an unbuilt row starts without laying out
  /// every row before it, and the anchor needs none of them.
  void _revealEntry(int pageIndex, int entryIndex, {double alignment = 0.3}) {
    if (!mounted) return;
    final key = _entryKeyRegistry.keyFor(pageIndex, entryIndex);
    if (key.currentContext?.findRenderObject()?.attached ?? false) {
      Scrollable.ensureVisible(
        key.currentContext!,
        alignment: alignment,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }

    final slice = ref.read(activeDocumentSliceProvider);
    if (slice == null) return;
    final local = pageIndex - slice.absolutePageStart;
    if (local < 0 || local >= slice.pages.length) return;
    _anchorAt((pageIndex, entryIndex));
    // The anchor puts the row at the top; settle it at [alignment] once the
    // rows above it are there to scroll into.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = key.currentContext;
      if (!mounted || context == null) return;
      Scrollable.ensureVisible(context, alignment: alignment);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Listen to active tab changes
    ref.listen<int>(activeTabIndexProvider, (previous, next) {
      if (previous != null && previous != next) {
        _switchingTabs = true;

        // Save the previous tab's offset, by its index. Closing the active
        // tab passes through -1, so a closed tab is never saved. Closing a
        // tab before the active one moves the index before removing the tab
        // (closeTabProvider), so `previous` still names the active tab here.
        if (previous >= 0 && next >= 0) {
          _saveScrollPosition(previous);
        }

        // A debounced save still pending from the old tab would otherwise
        // land on the new one.
        _scrollSaveDebounce?.cancel();

        // Opening a sutta opens a tab, so this also covers opening.
        _showToolbar();

        // Clear entry key registry — old tab's keys are stale
        _entryKeyRegistry.clear();

        // Layout is now per-tab and derived from activeReaderLayoutProvider
        // No need to override or reset - each tab remembers its own column mode

        // The pane is keyed by the tab's index, so a switch gets a fresh
        // scroll view that starts at the new tab's saved offset. The restore
        // after it renders finishes the job when that offset was past what the
        // first layout built. It also corrects the one case the key misses:
        // closing the active first tab leaves the index at 0, so the next tab
        // draws one frame at the closed tab's offset.
        if (next >= 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _switchingTabs = false;
            _restoreScrollWithRetry();
          });
        } else {
          _switchingTabs = false;
          // No active tab (all tabs closed) — the reader shows the empty
          // state, so the app bar must not stay tinted.
          ref.read(readerScrolledUnderProvider.notifier).state = false;
        }
      }
    });

    // Previous / Next change the tab's sutta in place.
    ref.listen<String?>(activeNodeKeyProvider, (previous, next) {
      if (previous != next) _showToolbar();
    });

    // The IndexedStack keeps the reader mounted in other sections, so a
    // return to it is only seen here.
    ref.listen<AppSection>(selectedAppSectionProvider, (previous, next) {
      if (previous != next && next == AppSection.reader) _showToolbar();
    });

    // Restore scroll position once the unit's pages are actually on screen.
    // Watches the slice rather than the document, because the document can
    // arrive before the page plan does and there is nothing to scroll within
    // until both are in.
    ref.listen<DocumentSlice?>(activeDocumentSliceProvider, (previous, next) {
      if (next != null && previous == null) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _restoreScrollWithRetry(),
        );
      }
    });

    // The two listeners below write the tab (an anchor), so they listen to the
    // notifiers that change, not to the active tab's derived providers. A
    // derived provider's listener runs inside Riverpod's refresh pass, where a
    // tab write rebuilds activeTabProvider a second time; Riverpod 3 throws
    // on that in debug and stops refreshing (riverpod#4808). These run inside
    // the action itself (a layout pick, Next), before any rebuild. So they
    // also see a close half-done: the per-tab search map shifted, the active
    // index not yet moved.

    // Layout changes — sync reading position by logical entry, not pixels.
    // Pixel offsets are meaningless across layouts (stacked is ~2x taller than
    // side-by-side per entry). The entry at the viewport top becomes the
    // anchor, so the new layout opens on it and builds nothing above it.
    // Same length with a new layout at the active index is a layout switch:
    // only updateActiveTabLayoutProvider rewrites a tab's layout.
    ref.listen(tabsProvider, (previous, next) {
      if (previous == null) return;
      // A tab opened or closed. Per-tab state keyed by position is about to
      // shift (closeTabProvider re-indexes the search map before it moves the
      // active index), so treat it as a tab switch until the next frame.
      if (previous.length != next.length) {
        _switchingTabs = true;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _switchingTabs = false,
        );
        return;
      }
      if (_switchingTabs) return;
      final index = ref.read(activeTabIndexProvider);
      if (index < 0 || index >= next.length) return;
      if (previous[index].layout == next[index].layout) return;

      // Capture top-visible entry from the OLD layout (still mounted)
      final topEntry = _entryKeyRegistry.findTopVisibleEntry(_scrollController);
      // Clear stale keys from old layout before rebuild
      _entryKeyRegistry.clear();
      _anchorAt(topEntry);

      // Match set is layout-scoped — refresh against the new layout. After
      // the anchor, so the first match it reveals wins, as before. Tab
      // switches skip all this: each tab's matches already fit its layout.
      ref.read(inPageSearchStatesProvider.notifier).recomputeActiveTabMatches();
    });

    // In-page search changes trigger scroll-to-match, and bring the toolbar
    // back when find closes. The active tab's entry, read as
    // activeInPageSearchStateProvider does.
    ref.listen(inPageSearchStatesProvider, (previous, next) {
      final index = ref.read(activeTabIndexProvider);
      final before = previous?[index];
      final after = next[index] ?? InPageSearchState();
      if (after.currentMatch != null &&
          after.revealCount != before?.revealCount &&
          !_switchingTabs) {
        _scrollToCurrentMatch(after);
      }
      if ((before?.isVisible ?? false) && !after.isVisible) _showToolbar();
    });

    // The unit resolves before its text does, so both are watched: the unit
    // says which file and which rows, the document supplies them.
    final unitAsync = ref.watch(activeReaderUnitProvider);
    final contentAsync = ref.watch(currentBJTDocumentProvider);
    final slice = ref.watch(activeDocumentSliceProvider);
    final anchor = ref.watch(activeAnchorProvider);
    // Watch per-tab reader layout (each tab remembers its own setting)
    final readerLayout = ref.watch(activeReaderLayoutProvider);
    // Watch selected word to conditionally mount the dictionary sheet
    final selectedWord = ref.watch(selectedDictionaryWordProvider);

    // Watch in-page search state for the active tab
    final searchState = ref.watch(activeInPageSearchStateProvider);

    // The sutta on either side of this unit, for the toolbar's step buttons
    // and the pills after the text. Each is null at the corpus edge, and its
    // buttons are then absent. Named as the breadcrumb names it.
    final nodeKey = ref.watch(activeNodeKeyProvider);
    final language = ref.watch(effectiveContentLanguageProvider);
    final letterOptions = ref.watch(paliLetterOptionsProvider);
    ReaderStepTarget? stepTarget(ReaderStep step) {
      if (nodeKey == null) return null;
      final leaf = ref.watch(neighbourLeafProvider((nodeKey, step)));
      if (leaf == null) return null;
      return (
        step: step,
        name: formatNodeLabel(leaf, language, letterOptions),
        onTap: () => _navigateToSutta(leaf),
      );
    }

    final previous = stepTarget(ReaderStep.previous);
    final next = stepTarget(ReaderStep.next);

    // Computed once here so IgnorePointer, ExcludeFocus, AnimatedOpacity,
    // AnimatedSlide and the toolbar's menus all read the same flag. Pinned
    // for screen readers, to whom a control that moves away is lost.
    final hasContent = slice != null && !slice.isEmpty;
    final showToolbar =
        hasContent &&
        !searchState.isVisible &&
        (MediaQuery.accessibleNavigationOf(context) || _toolbarAutoHide.shown);

    return Stack(
      children: [
        // Main content area
        Column(
          children: [
            Expanded(
              child: Focus(
                focusNode: _textFocus,
                child: _buildBody(
                  context,
                  unitAsync: unitAsync,
                  contentAsync: contentAsync,
                  slice: slice,
                  anchor: anchor,
                  readerLayout: readerLayout,
                  searchState: searchState,
                  footer: previous == null && next == null
                      ? null
                      : ReaderStepFooter(previous: previous, next: next),
                ),
              ),
            ),
          ],
        ),
        // In-page search bar (floating at top).
        // Mobile: full-width edge-to-edge. Tablet/desktop: right-anchored with
        // a capped width (Chrome/Safari/VS Code pattern — close button lands
        // where the eye expects it). Breakpoint comes from ResponsiveUtils so
        // it stays in sync with the rest of the app's layout decisions.
        // The inner ValueKey on InPageSearchBar (below) gives a fresh widget
        // instance per tab so the controller text resets; the outer key on the
        // Positioned is a separate concern — see its note.
        if (searchState.isVisible)
          Positioned(
            // Stable key so the Stack matches this child by identity. Without
            // it, inserting this child shifts the siblings below by one slot,
            // and an element of one gets reused to render another for a frame
            // (it once made the toolbar flash in on every open).
            key: const ValueKey('in-page-search-bar'),
            top: 8,
            right: 16,
            left: ResponsiveUtils.isMobile(context) ? 16 : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: InPageSearchBar.maxWidthOnLargeScreens,
              ),
              child: InPageSearchBar(
                key: ValueKey(
                  'search-bar-${ref.watch(activeTabIndexProvider)}',
                ),
              ),
            ),
          ),
        // The action toolbar at top-right. It hides while the reader reads on
        // and comes back on a scroll up ([ToolbarAutoHide]).
        // IgnorePointer and ExcludeFocus keep a hidden toolbar out of reach.
        if (hasContent)
          Positioned(
            // Keyed so reconciliation pins this to the toolbar's element no
            // matter what conditional siblings appear/disappear above it (see
            // the search-bar key note above).
            key: const ValueKey('reader-actions-top'),
            top: 12,
            // Bounded on both sides so the toolbar gets the width it may use.
            left: 16,
            right: 16,
            child: IgnorePointer(
              ignoring: !showToolbar,
              child: ExcludeFocus(
                excluding: !showToolbar,
                child: AnimatedOpacity(
                  opacity: showToolbar ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: AnimatedSlide(
                    offset: showToolbar ? Offset.zero : const Offset(0, -0.3),
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: Align(
                      alignment: Alignment.topRight,
                      // Shrinks the toolbar a little on the narrowest phones
                      // rather than letting it overflow.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topRight,
                        child: ReaderActionToolbar(
                          visible: showToolbar,
                          onSearchTap: () => ref
                              .read(inPageSearchStatesProvider.notifier)
                              .openSearch(),
                          previous: previous,
                          next: next,
                          onScrollToBeginning: _isScrolledDown
                              ? _scrollToBeginning
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        // Non-modal dictionary bottom sheet overlay
        // Only mounted when a word is selected (conditional mounting for performance)
        if (selectedWord != null)
          const DictionaryBottomSheet(key: ValueKey('dictionary-sheet')),
      ],
    );
  }

  /// The reader's content area, across the states its two inputs can be in.
  ///
  /// Errors are reported from whichever half failed, and loading covers both:
  /// a unit with no text yet looks the same to a reader as text with no unit.
  Widget _buildBody(
    BuildContext context, {
    required AsyncValue<ReaderUnit?> unitAsync,
    required AsyncValue<Object?> contentAsync,
    required DocumentSlice? slice,
    required (int, int)? anchor,
    required ReaderLayout readerLayout,
    required InPageSearchState searchState,
    required Widget? footer,
  }) {
    final failure = unitAsync.error ?? contentAsync.error;
    if (failure != null) {
      // No Retry / no widget-level logging:
      //   - BJTDataSource logs the raw error + stack trace at the catch site,
      //     so DevTools shows the real cause.
      //   - The text comes from this device's own copy of `bjt.db`, so a
      //     retry cannot fix what went wrong reading it.
      final variant = statusVariantForError(failure);
      final l10n = AppLocalizations.of(context);
      return StatusMessageView(
        variant: variant,
        title: variant == StatusVariant.offline
            ? l10n.statusOfflineTitle
            : l10n.errorLoadingContent,
        description: variant == StatusVariant.offline
            ? l10n.statusOfflineDescription
            : l10n.statusErrorDescription,
      );
    }

    // No tab, or a tab with no unit — the homage, then the first-run hint.
    if (unitAsync.hasValue && unitAsync.value == null) {
      final l10n = AppLocalizations.of(context);
      // Beautified directly, not through `formatContentLabel`: that seam keys
      // on Content Language, but which homage shows is decided by App Language
      // (the Sinhala string is Pali, the English one its translation). The
      // transformer is a no-op on the English rendering.
      return StatusMessageView(
        variant: StatusVariant.info,
        leading: const AppEmblem(),
        title: beautifyPaliText(
          l10n.readerEmptyHomage,
          ref.watch(paliLetterOptionsProvider),
        ),
        description: l10n.statusSelectSuttaToRead,
      );
    }

    if (slice == null) {
      return const StatusMessageView(variant: StatusVariant.loading);
    }

    if (slice.isEmpty) {
      return StatusMessageView(
        variant: StatusVariant.empty,
        // The user didn't search — search_off is wrong here.
        // menu_book_outlined matches the reader's vocabulary
        // (also used for the "select a sutta" info hint).
        iconOverride: Icons.menu_book_outlined,
        title: AppLocalizations.of(context).statusNoContentToDisplay,
      );
    }

    return _clearOnTap(
      _buildContentLayout(
        context,
        slice,
        anchor,
        readerLayout,
        searchState,
        footer,
      ),
    );
  }

  /// Calls [_clearAllHighlights] on any tap on the page, as a browser clears
  /// a link-to-text highlight.
  ///
  /// A raw [Listener] joins no gesture arena, so the selection and a word
  /// still get the click. On pointer-up, not down: on a word tap the clear
  /// and the new word land in the same frame, so the dictionary sheet swaps
  /// its word instead of closing and reopening.
  Widget _clearOnTap(Widget child) {
    return Listener(
      onPointerDown: (event) {
        if (event.buttons & kPrimaryButton == 0) return;
        _tapPointer = event.pointer;
        _tapDownPosition = event.position;
      },
      onPointerUp: (event) {
        final down = _tapDownPosition;
        if (event.pointer != _tapPointer || down == null) return;
        _tapPointer = null;
        _tapDownPosition = null;
        final slop = computeHitSlop(
          event.kind,
          MediaQuery.maybeGestureSettingsOf(context),
        );
        if ((event.position - down).distance <= slop) _clearAllHighlights();
      },
      onPointerCancel: (event) {
        if (event.pointer == _tapPointer) _tapDownPosition = null;
      },
      child: child,
    );
  }

  /// Clears the dictionary and search highlights and closes the dictionary
  /// sheet. A text selection clears itself: it gets the same click.
  void _clearAllHighlights() {
    // Clear dictionary and FTS highlights (per-tab for FTS)
    ref.read(dictionaryHighlightProvider.notifier).state = null;
    ref.read(selectedDictionaryWordProvider.notifier).state = null;
    ref.read(ftsHighlightProvider.notifier).clearForActiveTab();
  }

  /// Handles word tap for dictionary lookup.
  /// If there's an active text selection, clears it instead of opening dictionary.
  void _handleWordTap(String word) {
    // If there's an active text selection, clear it and don't open dictionary
    if (ref.read(hasActiveSelectionProvider)) {
      FocusManager.instance.primaryFocus?.unfocus();
      // Clear the highlight that was set by TextEntryWidget before this callback
      ref.read(dictionaryHighlightProvider.notifier).state = null;
      return;
    }
    // Open dictionary lookup — pass word with conjuncts intact so the
    // dictionary bottom sheet displays proper bound letters in the text field.
    // The lookup itself strips ZWJ via computeEffectiveQuery/normalizeText.
    ref.read(selectedDictionaryWordProvider.notifier).state = word;
  }

  /// Delegates to the appropriate pane widget based on reader layout.
  ///
  /// Keyed by the tab's index, so a tab switch starts a fresh scroll view at
  /// that tab's saved offset rather than keeping the last tab's. Its scrolling
  /// drives the toolbar; the dictionary sheet sits beside it, so the sheet's
  /// own list never reaches [_onScrollNotification].
  Widget _buildContentLayout(
    BuildContext context,
    DocumentSlice slice,
    (int, int)? anchor,
    ReaderLayout readerLayout,
    InPageSearchState searchState,
    Widget? footer,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: KeyedSubtree(
        key: ValueKey(ref.watch(activeTabIndexProvider)),
        child: _buildPane(slice, anchor, readerLayout, searchState, footer),
      ),
    );
  }

  Widget _buildPane(
    DocumentSlice slice,
    (int, int)? anchor,
    ReaderLayout readerLayout,
    InPageSearchState searchState,
    Widget? footer,
  ) {
    switch (readerLayout) {
      case ReaderLayout.paliOnly:
        return SingleColumnPane(
          scrollController: _scrollController,
          slice: slice,
          anchor: anchor,
          searchState: searchState,
          languageCode: 'pi',
          enableDictionaryLookup: true,
          entryKeyRegistry: _entryKeyRegistry,
          onWordTap: _handleWordTap,
          onSelectionChanged: onSelectionChanged,
          contextMenuBuilder: buildSelectionContextMenu,
          footer: footer,
        );
      case ReaderLayout.sinhalaOnly:
        return SingleColumnPane(
          scrollController: _scrollController,
          slice: slice,
          anchor: anchor,
          searchState: searchState,
          languageCode: 'si',
          enableDictionaryLookup: false,
          entryKeyRegistry: _entryKeyRegistry,
          onWordTap: _handleWordTap,
          onSelectionChanged: onSelectionChanged,
          contextMenuBuilder: buildSelectionContextMenu,
          footer: footer,
        );
      case ReaderLayout.sideBySide:
        return DualColumnPane(
          scrollController: _scrollController,
          slice: slice,
          anchor: anchor,
          searchState: searchState,
          entryKeyRegistry: _entryKeyRegistry,
          onWordTap: _handleWordTap,
          onSelectionChanged: onSelectionChanged,
          contextMenuBuilder: buildSelectionContextMenu,
          footer: footer,
        );
      case ReaderLayout.stacked:
        return StackedPane(
          scrollController: _scrollController,
          slice: slice,
          anchor: anchor,
          searchState: searchState,
          entryKeyRegistry: _entryKeyRegistry,
          onWordTap: _handleWordTap,
          onSelectionChanged: onSelectionChanged,
          contextMenuBuilder: buildSelectionContextMenu,
          footer: footer,
        );
    }
  }
}

/// A [ScrollController] whose new scroll positions start at [_initialOffset]
/// rather than at a fixed offset.
class _TabScrollController extends ScrollController {
  _TabScrollController(this._initialOffset);

  final double Function() _initialOffset;

  @override
  double get initialScrollOffset => _initialOffset();
}
