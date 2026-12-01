/// Widget tests for SearchResultsPanel — edge cases that need mocked state.
///
/// These complement the E2E integration tests in `integration_test/search/`.
/// Only scenarios that need exact state are kept here: loading states, error
/// states, boundary badge values, "See all", group expansion, the sutta
/// reference jump row and callback wiring.
library;

import 'dart:io' show SocketException;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/core/localization/app_localizations_delegates.dart';
import 'package:the_wisdom_project/core/localization/l10n/app_localizations.dart';
import 'package:the_wisdom_project/domain/entities/content/content_language.dart';
import 'package:the_wisdom_project/domain/entities/failure.dart';
import 'package:the_wisdom_project/domain/entities/navigation/tipitaka_tree_node.dart';
import 'package:the_wisdom_project/domain/entities/search/grouped_search_result.dart';
import 'package:the_wisdom_project/domain/entities/search/search_result_type.dart';
import 'package:the_wisdom_project/domain/entities/search/search_result.dart';
import 'package:the_wisdom_project/presentation/providers/content_language_provider.dart';
import 'package:the_wisdom_project/presentation/providers/navigation_tree_provider.dart';
import 'package:the_wisdom_project/presentation/keyboard/search_result_stops.dart';
import 'package:the_wisdom_project/presentation/providers/search_provider.dart';
import 'package:the_wisdom_project/presentation/providers/search_results_focus_provider.dart';
import 'package:the_wisdom_project/presentation/providers/search_state.dart';
import 'package:the_wisdom_project/presentation/providers/suttacentral_provider.dart';
import 'package:the_wisdom_project/presentation/widgets/common/status_message_view.dart';
import 'package:the_wisdom_project/presentation/widgets/search/highlighted_fts_search_text.dart';
import 'package:the_wisdom_project/presentation/widgets/search/search_results_panel.dart';
import 'package:the_wisdom_project/presentation/widgets/search/secondary_match_tile.dart';
import 'package:wisdom_shared/wisdom_shared.dart';

import '../../helpers/fake_search_state_notifier.dart';
import '../../helpers/pump_app.dart';

/// Helper to pump SearchResultsPanel with a given [SearchState].
///
/// Returns the [FakeSearchStateNotifier] so a test can mutate state at runtime
/// (e.g. flip the search language). Extra [overrides] let a test supply a real
/// navigation tree / display language for the result-tile label tests.
/// [width] sets the panel's width; null fills the screen.
Future<FakeSearchStateNotifier> _pumpPanel(
  WidgetTester tester, {
  required SearchState state,
  void Function(SearchResult)? onResultTap,
  List<Override> overrides = const [],
  double? width,
}) async {
  final panel = SearchResultsPanel(onResultTap: onResultTap);
  final notifier = FakeSearchStateNotifier(state);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // The result tile re-derives its labels in the active Content
        // Language (`searchResultLabels`), which reads keyValueStoreProvider —
        // defaultTestOverrides() supplies an in-memory store for it.
        ...defaultTestOverrides(),
        searchStateProvider.overrideWith((ref) => notifier),
        ...overrides,
      ],
      child: MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: width == null
              ? panel
              : Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(width: width, child: panel),
                ),
        ),
      ),
    ),
  );
  return notifier;
}

void main() {
  group('SearchResultsPanel — edge cases (mocked state)', () {
    // ── Loading states ──────────────────────────────────────────────────

    testWidgets('shows loading indicator when isLoading is true (All tab)', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        state: const SearchState(
          rawQueryText: 'test',
          effectiveQueryText: 'test',
          isLoading: true,
          selectedResultType: SearchResultType.topResults,
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets(
      'shows loading indicator when fullResults is loading (specific tab)',
      (tester) async {
        await _pumpPanel(
          tester,
          state: const SearchState(
            rawQueryText: 'test',
            effectiveQueryText: 'test',
            selectedResultType: SearchResultType.title,
            fullResults: AsyncValue.loading(),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    // ── Error state ─────────────────────────────────────────────────────

    testWidgets('generic error → errorLoadingSearch, no raw leak, no Retry', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        state: SearchState(
          rawQueryText: 'metta',
          effectiveQueryText: 'metta',
          selectedResultType: SearchResultType.title,
          fullResults: AsyncValue.error(
            Exception('LEAKED-RAW-MESSAGE'),
            StackTrace.current,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Error loading results'), findsOneWidget);
      expect(find.text('Please try again in a moment.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      // Retry was removed — error states are non-actionable now.
      expect(find.text('Retry'), findsNothing);
      expect(find.byIcon(Icons.refresh), findsNothing);
      // Raw error.toString() must NOT be on screen.
      expect(find.textContaining('LEAKED-RAW-MESSAGE'), findsNothing);
    });

    testWidgets('Failure wrapping a SocketException → offline copy, no Retry', (
      tester,
    ) async {
      // SocketException's runtime type name is matched by the classifier,
      // and `Failure.error` is unwrapped one level — so this routes the
      // panel to the offline preset.
      const failure = Failure.dataLoadFailure(
        message: 'fts',
        error: SocketException('failed host lookup'),
      );
      await _pumpPanel(
        tester,
        state: SearchState(
          rawQueryText: 'metta',
          effectiveQueryText: 'metta',
          selectedResultType: SearchResultType.title,
          fullResults: AsyncValue.error(failure, StackTrace.current),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cannot reach the server'), findsOneWidget);
      expect(find.text('Check your connection and try again.'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      // Retry was removed; on web the user can refresh the page instead.
      expect(find.text('Retry'), findsNothing);
    });

    testWidgets('a failed Top results search shows the error, not "invalid"', (
      tester,
    ) async {
      // "?something" used to fail the FTS query, and this tab showed
      // "Enter a valid search query" while Full text showed the error.
      await _pumpPanel(
        tester,
        state: SearchState(
          rawQueryText: 'metta',
          effectiveQueryText: 'metta',
          selectedResultType: SearchResultType.topResults,
          groupedResults: AsyncValue.error(
            const Failure.dataLoadFailure(message: 'fts'),
            StackTrace.current,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Error loading results'), findsOneWidget);
      expect(find.text('Enter a valid search query'), findsNothing);
    });

    testWidgets('no query on Top results still says "invalid"', (tester) async {
      await _pumpPanel(
        tester,
        state: const SearchState(
          rawQueryText: '?',
          selectedResultType: SearchResultType.topResults,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid search query'), findsOneWidget);
      expect(find.text('Error loading results'), findsNothing);
    });

    // ── Badge boundary values ───────────────────────────────────────────

    testWidgets('zero count badges show "0" on all 3 category tabs', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        state: const SearchState(
          rawQueryText: 'test',
          effectiveQueryText: 'test',
          countByResultType: {
            SearchResultType.topResults: 0,
            SearchResultType.title: 0,
            SearchResultType.fullText: 0,
            SearchResultType.definition: 0,
          },
        ),
      );

      // Three "0" badges (Title, Full text, Definition — not Top Results).
      expect(find.text('0'), findsNWidgets(3));
    });

    testWidgets('badge at exactly 100 shows "100", not "100+"', (tester) async {
      await _pumpPanel(
        tester,
        state: const SearchState(
          rawQueryText: 'test',
          effectiveQueryText: 'test',
          countByResultType: {SearchResultType.title: 100},
        ),
      );

      expect(find.text('100'), findsOneWidget);
      // Only the invisible "100+" that holds the badge's width.
      expect(find.text('100+'), findsOneWidget);
    });

    // ── "See all" in the Top results headers ────────────────────────────

    // One title row in Top results; only the counts change per test.
    SearchState topResultsWith(Map<SearchResultType, int> counts) =>
        SearchState(
          rawQueryText: 'metta',
          effectiveQueryText: 'metta',
          groupedResults: const AsyncValue.data(
            GroupedSearchResult(
              resultsByType: {
                SearchResultType.title: [
                  SearchResult(
                    id: 'title_sn-1',
                    editionId: 'bjt',
                    resultType: SearchResultType.title,
                    title: 'මෙත්තසුත්තං',
                    subtitle: 'සුත්තනිපාතො',
                    matchedText: '',
                    contentFileId: 'sn-1',
                    pageIndex: 0,
                    entryIndex: 0,
                    nodeKey: 'sn-1',
                    language: 'pali',
                  ),
                ],
              },
            ),
          ),
          countByResultType: counts,
        );

    testWidgets('no "See all" before the counts load', (tester) async {
      await _pumpPanel(tester, state: topResultsWith({}));
      await tester.pumpAndSettle();

      expect(find.text('TITLES'), findsOneWidget);
      expect(find.text('See all'), findsNothing);
    });

    testWidgets('no "See all" when the section shows every result', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        state: topResultsWith({SearchResultType.title: 1}),
      );
      await tester.pumpAndSettle();

      expect(find.text('TITLES'), findsOneWidget);
      expect(find.text('See all'), findsNothing);
    });

    testWidgets('"See all" opens the Titles tab when there are more results', (
      tester,
    ) async {
      final notifier = await _pumpPanel(
        tester,
        state: topResultsWith({SearchResultType.title: 5}),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();

      expect(notifier.state.selectedResultType, SearchResultType.title);
      // The tab bar follows the state: Titles is the second tab.
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 1);
    });

    testWidgets('the results are where the ↓ key looks for them', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        state: topResultsWith({SearchResultType.title: 5}),
      );
      await tester.pumpAndSettle();

      final results = ProviderScope.containerOf(
        tester.element(find.byType(SearchResultsPanel)),
      ).read(searchResultsFocusNodeProvider);
      final seeAll = Focus.of(tester.element(find.text('See all')));
      expect(searchResultStops(results), contains(seeAll));
    });

    testWidgets('the panel focus node wraps everything focusable', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        state: topResultsWith({SearchResultType.title: 5}),
      );
      await tester.pumpAndSettle();

      final panel = ProviderScope.containerOf(
        tester.element(find.byType(SearchResultsPanel)),
      ).read(searchPanelFocusNodeProvider);
      // Everything Tab reaches in this app is the panel's: chips, category
      // tabs and results.
      final focusable = FocusManager.instance.rootScope.traversalDescendants
          .where((node) => node is! FocusScopeNode)
          .toList();
      expect(focusable, isNotEmpty);
      expect(panel.traversalDescendants, containsAll(focusable));
    });

    // ── "Show N more" in a full-text group ──────────────────────────────

    testWidgets('"Show 2 more" shows the hidden matches and "Show less"', (
      tester,
    ) async {
      // Three matches in one sutta: one primary row and two hidden ones.
      SearchResult match(int entryIndex) => SearchResult(
        id: 'fts_dn-1_$entryIndex',
        editionId: 'bjt',
        resultType: SearchResultType.fullText,
        title: 'බ්‍රහ්මජාලසුත්තං',
        subtitle: 'දීඝනිකායො',
        matchedText: 'එවං මෙ සුතං',
        contentFileId: 'dn-1',
        pageIndex: 0,
        entryIndex: entryIndex,
        nodeKey: 'dn-1',
        language: 'pali',
      );

      await _pumpPanel(
        tester,
        state: SearchState(
          rawQueryText: 'සුතං',
          effectiveQueryText: 'සුතං',
          selectedResultType: SearchResultType.fullText,
          fullResults: AsyncValue.data([match(0), match(1), match(2)]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SecondaryMatchTile), findsNothing);

      await tester.tap(find.text('Show 2 more'));
      await tester.pumpAndSettle();

      expect(find.text('Show less'), findsOneWidget);
      expect(find.byType(SecondaryMatchTile), findsNWidgets(2));
    });

    testWidgets('neither tile renders a formatting marker', (tester) async {
      // Both tiles must read `plainMatchedText`, not the raw `matchedText`.
      // The FTS index never saw the markers, so a tile matching the raw
      // string cannot locate the hit it was handed — that crashed the tile
      // with "RangeError (length) ... -1". `matchedText` stays raw on purpose,
      // so only the tiles' choice of accessor keeps the markers off screen.
      // docs/todo/search/word-joining-characters-in-the-fts-index.md
      SearchResult match(int entryIndex) => SearchResult(
        id: 'fts_dn-1_$entryIndex',
        editionId: 'bjt',
        resultType: SearchResultType.fullText,
        title: 'බ්‍රහ්මජාලසුත්තං',
        subtitle: 'දීඝනිකායො',
        matchedText: '**ඡන්දරාගවෙමත්තතා**ති එවං{1} මෙ සුතං',
        contentFileId: 'dn-1',
        pageIndex: 0,
        entryIndex: entryIndex,
        nodeKey: 'dn-1',
        language: 'pali',
      );

      await _pumpPanel(
        tester,
        state: SearchState(
          rawQueryText: 'ඡන්දරාගවෙමත්තතාති',
          effectiveQueryText: 'ඡන්දරාගවෙමත්තතාති',
          selectedResultType: SearchResultType.fullText,
          fullResults: AsyncValue.data([match(0), match(1)]),
        ),
      );
      await tester.pumpAndSettle();

      // Reveal the secondary tile too, so both call sites are covered.
      await tester.tap(find.text('Show 1 more'));
      await tester.pumpAndSettle();

      final snippets = tester
          .widgetList<RichText>(
            find.descendant(
              of: find.byType(HighlightedFtsSearchText),
              matching: find.byType(RichText),
            ),
          )
          // The pali branch welds conjuncts, which inserts ZWJs — undo that
          // so the expectation is about markers, not letter shapes.
          .map((w) => removeConjunctFormatting(w.text.toPlainText()))
          .toList();

      expect(snippets, hasLength(2), reason: 'primary tile + secondary tile');
      for (final snippet in snippets) {
        expect(snippet, isNot(contains('*')));
        expect(snippet, isNot(contains('{')));
        expect(snippet, contains('ඡන්දරාගවෙමත්තතාති'));
      }
    });

    // ── Callback wiring ─────────────────────────────────────────────────
    // The panel has no close button: the search field's back arrow closes
    // it (integration_test/search_mode_test.dart).

    testWidgets('onResultTap callback fires when result is tapped', (
      tester,
    ) async {
      SearchResult? tappedResult;
      const result = SearchResult(
        id: 'test_id',
        editionId: 'bjt',
        resultType: SearchResultType.title,
        title: 'Metta Sutta',
        subtitle: 'Sutta Nipata',
        matchedText: '',
        contentFileId: 'sn-1',
        pageIndex: 0,
        entryIndex: 0,
        nodeKey: 'sn-1',
        language: 'pali',
      );

      await _pumpPanel(
        tester,
        state: const SearchState(
          rawQueryText: 'metta',
          effectiveQueryText: 'metta',
          fullResults: AsyncValue.data([result]),
          selectedResultType: SearchResultType.title,
        ),
        onResultTap: (r) => tappedResult = r,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ListTile));
      await tester.pump();

      expect(tappedResult, isNotNull);
      expect(tappedResult?.title, equals('Metta Sutta'));
    });
  });

  // ── Result tabs in the narrowest side panel ──────────────────────────────
  //
  // 300px is the side panel's minimum, where the four tabs don't fit (M11 in
  // search-width-checks-test-plan.md).
  group('SearchResultsPanel — result tabs in a 300px panel', () {
    const state = SearchState(
      rawQueryText: 'metta',
      effectiveQueryText: 'metta',
      groupedResults: AsyncValue.data(GroupedSearchResult(resultsByType: {})),
      countByResultType: {
        SearchResultType.title: 12,
        SearchResultType.fullText: 140,
        SearchResultType.definition: 30,
      },
    );

    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      testWidgets('a ${kind.name} drag brings the last tab on screen', (
        tester,
      ) async {
        await _pumpPanel(tester, state: state, width: 300);
        await tester.pumpAndSettle();

        final panel = tester.getRect(find.byType(SearchResultsPanel));
        Rect lastTab() => tester.getRect(
          find.ancestor(
            of: find.text('Definitions'),
            matching: find.byType(Tab),
          ),
        );
        expect(
          lastTab().right,
          greaterThan(panel.right),
          reason: 'the tabs must not fit, or there is nothing to drag',
        );

        await tester.dragFrom(
          tester.getCenter(find.byType(TabBar)),
          const Offset(-600, 0),
          kind: kind,
        );
        await tester.pumpAndSettle();

        expect(
          panel.right - lastTab().right,
          greaterThanOrEqualTo(8),
          reason: 'the bar ends with 8px of padding, as it starts',
        );
      });
    }
  });

  // ── Result-tile label follows the search-display language (§4b) ──────────
  //
  // The payoff of the whole feature: a result tile renders its title in the
  // language the search is scoped to (not the repo-tagged language), and flips
  // live when the toggle changes. This transitively exercises
  // effectiveSearchDisplayLanguageProvider → searchResultLabels → the tile.
  group('SearchResultsPanel — tile label tracks the search language', () {
    // A node whose Pali and Sinhala names differ, so the rendered title reveals
    // which display language won. (Pali is in Sinhala script in real data; here
    // the Pali name is Latin only so the two are unmistakably distinct on screen.)
    final tree = [
      const TipitakaTreeNode(
        nodeKey: 'dn-1',
        paliName: 'Brahmajālasutta',
        sinhalaName: 'බ්‍රහ්මජාලසූත්‍රය',
        hierarchyLevel: 2,
        entryPageIndex: 0,
        entryIndexInPage: 0,
        parentNodeKey: null,
        contentFileId: 'dn-1',
      ),
    ];

    const result = SearchResult(
      id: 'title_dn-1',
      editionId: 'bjt',
      resultType: SearchResultType.title,
      title: 'Brahmajālasutta',
      subtitle: 'Dīgha Nikāya',
      matchedText: '',
      contentFileId: 'dn-1',
      pageIndex: 0,
      entryIndex: 0,
      nodeKey: 'dn-1',
      language: 'pali',
    );

    SearchState stateWith({required bool pali, required bool sinhala}) =>
        SearchState(
          rawQueryText: 'metta',
          effectiveQueryText: 'metta',
          selectedResultType: SearchResultType.title,
          fullResults: const AsyncValue.data([result]),
          searchInPali: pali,
          searchInSinhala: sinhala,
        );

    List<Override> treeOverrides(ContentLanguage reading) => [
      navigationTreeProvider.overrideWith((ref) async => tree),
      effectiveContentLanguageProvider.overrideWithValue(reading),
    ];

    testWidgets('both on + reading Sinhala → tile shows the Sinhala name', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        state: stateWith(pali: true, sinhala: true),
        overrides: treeOverrides(ContentLanguage.sinhala),
      );
      await tester.pumpAndSettle();

      expect(find.text('බ්‍රහ්මජාලසූත්‍රය'), findsOneWidget);
      expect(find.text('Brahmajālasutta'), findsNothing);
    });

    testWidgets(
      'Pali-only overrides a Sinhala reading pref → tile shows the Pali name',
      (tester) async {
        // Narrowing the search to Pali must reach the pixels, even though the
        // user reads in Sinhala.
        await _pumpPanel(
          tester,
          state: stateWith(pali: true, sinhala: false),
          overrides: treeOverrides(ContentLanguage.sinhala),
        );
        await tester.pumpAndSettle();

        expect(find.text('Brahmajālasutta'), findsOneWidget);
        expect(find.text('බ්‍රහ්මජාලසූත්‍රය'), findsNothing);
      },
    );

    testWidgets(
      'flipping the toggle re-renders the tile into the other language',
      (tester) async {
        final notifier = await _pumpPanel(
          tester,
          state: stateWith(pali: true, sinhala: true),
          overrides: treeOverrides(ContentLanguage.sinhala),
        );
        await tester.pumpAndSettle();

        // Starts in Sinhala (both on + Sinhala reading pref).
        expect(find.text('බ්‍රහ්මජාලසූත්‍රය'), findsOneWidget);

        // Narrow to Pali-only → the same tile must switch to the Pali name live.
        notifier.setLanguageFilter(pali: true, sinhala: false);
        await tester.pumpAndSettle();

        expect(find.text('Brahmajālasutta'), findsOneWidget);
        expect(find.text('බ්‍රහ්මජාලසූත්‍රය'), findsNothing);
      },
    );
  });

  // ── Sutta reference jump row ("MN15") ─────────────────────────────────────
  //
  // A sutta reference adds a jump row above the results. The normal search
  // still runs and finds nothing for "MN15"; no tab may say "no results" under
  // the sutta the row already shows.
  group('SearchResultsPanel — sutta reference jump row', () {
    // MN 15 as sc-to-bjt.json and tree.json have it.
    const mn15 = TipitakaTreeNode(
      nodeKey: 'mn-1-2-5',
      paliName: 'අනුමානසුත්තං',
      sinhalaName: 'අනුමාන සූත්‍රය',
      hierarchyLevel: 2,
      entryPageIndex: 37,
      entryIndexInPage: 0,
      parentNodeKey: 'mn-1-2',
      contentFileId: 'mn-1-2',
    );

    final overrides = <Override>[
      suttaCentralRefResolverProvider.overrideWith(
        (ref) => const SuttaCentralRefResolver({'mn15': 'mn-1-2-5'}),
      ),
      navigationTreeProvider.overrideWith((ref) async => [mn15]),
    ];

    // The normal search ran and found nothing, on every tab.
    SearchState emptySearch(String query, SearchResultType tab) => SearchState(
      rawQueryText: query,
      effectiveQueryText: query,
      selectedResultType: tab,
      groupedResults: const AsyncValue.data(
        GroupedSearchResult(resultsByType: {}),
      ),
      fullResults: const AsyncValue.data([]),
    );

    // One per empty branch: Top results reads groupedResults, every other tab
    // reads fullResults.
    for (final tab in [SearchResultType.topResults, SearchResultType.title]) {
      testWidgets('"MN15" on ${tab.name}: the jump row, no empty message', (
        tester,
      ) async {
        await _pumpPanel(
          tester,
          state: emptySearch('MN15', tab),
          overrides: overrides,
        );
        await tester.pumpAndSettle();

        expect(find.text('MN 15'), findsOneWidget);
        expect(find.byType(StatusMessageView), findsNothing);
      });
    }

    // Control: the message only goes when a jump row stands in for it.
    testWidgets('no jump row: an empty search still says "No results found"', (
      tester,
    ) async {
      await _pumpPanel(
        tester,
        state: emptySearch('anumana', SearchResultType.topResults),
        overrides: overrides,
      );
      await tester.pumpAndSettle();

      expect(find.text('MN 15'), findsNothing);
      expect(find.text('No results found'), findsOneWidget);
    });
  });
}
