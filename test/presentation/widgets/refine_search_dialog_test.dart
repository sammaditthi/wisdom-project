/// Widget tests for the පාළි / සිංහල language toggle in [RefineSearchDialog].
///
/// Focus is the toggle's *contract*: it renders the edition's languages, drives
/// `setLanguageFilter`, enforces "at least one language always on", and hides
/// itself when the edition has fewer than two languages. The scope tree is fed
/// an empty list so only the toggle is under test.
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/core/localization/app_localizations_delegates.dart';
import 'package:the_wisdom_project/core/localization/l10n/app_localizations.dart';
import 'package:the_wisdom_project/core/theme/app_theme.dart';
import 'package:the_wisdom_project/core/utils/pali_conjunct_transformer.dart';
import 'package:the_wisdom_project/core/utils/pali_letter_options.dart';
import 'package:the_wisdom_project/domain/entities/content/content_language.dart';
import 'package:the_wisdom_project/domain/entities/navigation/tipitaka_tree_node.dart';
import 'package:the_wisdom_project/presentation/providers/content_language_provider.dart';
import 'package:the_wisdom_project/presentation/providers/navigation_tree_provider.dart';
import 'package:the_wisdom_project/presentation/providers/search_provider.dart';
import 'package:the_wisdom_project/presentation/providers/search_state.dart';
import 'package:the_wisdom_project/presentation/widgets/search/refine_search_dialog.dart';

import '../../helpers/fake_search_state_notifier.dart';
import '../../helpers/pump_app.dart';

/// Also records `setLanguageFilter` calls.
class _RecordingSearchNotifier extends FakeSearchStateNotifier {
  _RecordingSearchNotifier(super.state);

  final List<({bool? pali, bool? sinhala})> languageCalls = [];

  @override
  void setLanguageFilter({bool? pali, bool? sinhala}) {
    languageCalls.add((pali: pali, sinhala: sinhala));
    super.setLanguageFilter(pali: pali, sinhala: sinhala);
  }
}

void main() {
  /// Pumps the dialog and returns the recording notifier so tests can inspect
  /// the `setLanguageFilter` calls it received.
  Future<_RecordingSearchNotifier> pumpDialog(
    WidgetTester tester, {
    required bool searchInPali,
    required bool searchInSinhala,
    required List<ContentLanguage> available,
    ContentLanguage reading = ContentLanguage.sinhala,
    List<TipitakaTreeNode> tree = const <TipitakaTreeNode>[],
  }) async {
    final notifier = _RecordingSearchNotifier(
      SearchState(
        rawQueryText: 'metta',
        searchInPali: searchInPali,
        searchInSinhala: searchInSinhala,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...defaultTestOverrides(),
          searchStateProvider.overrideWith((ref) => notifier),
          availableContentLanguagesProvider.overrideWithValue(available),
          // The tree rows render in this language.
          effectiveContentLanguageProvider.overrideWithValue(reading),
          // Empty by default: the scope section then builds nothing of
          // interest.
          navigationTreeProvider.overrideWith((ref) async => tree),
        ],
        child: MaterialApp(
          // The real theme: the toggle's own style has to win against the
          // app-wide `segmentedButtonTheme`, which only exists on these.
          theme: AppTheme.light(),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: RefineSearchDialog()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return notifier;
  }

  SegmentedButton<ContentLanguage> readToggle(WidgetTester tester) =>
      tester.widget<SegmentedButton<ContentLanguage>>(
        find.byType(SegmentedButton<ContentLanguage>),
      );

  testWidgets('renders both language segments, both selected when both on', (
    tester,
  ) async {
    await pumpDialog(
      tester,
      searchInPali: true,
      searchInSinhala: true,
      available: const [ContentLanguage.pali, ContentLanguage.sinhala],
    );

    // Header is present (mirror of the "hidden when <2 languages" test below).
    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(find.text('Pali'), findsOneWidget);
    expect(find.text('සිංහල'), findsOneWidget);
    expect(readToggle(tester).selected, {
      ContentLanguage.pali,
      ContentLanguage.sinhala,
    });
  });

  testWidgets('keeps its pill against the app-wide segmented shape', (
    tester,
  ) async {
    await pumpDialog(
      tester,
      searchInPali: true,
      searchInSinhala: true,
      available: const [ContentLanguage.pali, ContentLanguage.sinhala],
    );

    // Every other SegmentedButton is a soft rectangle from
    // `AppSegmentedButtonTheme`; this one is the deliberate exception — it
    // shares the pill with the filter chips beside it.
    final shape = readToggle(tester).style?.shape?.resolve({});
    expect(shape, isA<RoundedRectangleBorder>());
    expect(
      ((shape! as RoundedRectangleBorder).borderRadius as BorderRadius)
          .topLeft
          .x,
      100,
    );
  });

  testWidgets(
    'tapping a selected segment (both on) narrows the filter to the other',
    (tester) async {
      final notifier = await pumpDialog(
        tester,
        searchInPali: true,
        searchInSinhala: true,
        available: const [ContentLanguage.pali, ContentLanguage.sinhala],
      );

      // Tapping the (selected) Pali segment deselects it → only Sinhala remains.
      await tester.tap(find.text('Pali'));
      await tester.pumpAndSettle();

      expect(notifier.languageCalls, isNotEmpty);
      expect(notifier.languageCalls.last, (pali: false, sinhala: true));
    },
  );

  testWidgets(
    'MANDATORY: tapping the only selected segment cannot turn it off',
    (tester) async {
      // Only Pali is on. Its segment is locked (disabled), so a tap is a no-op —
      // the user can never reach "zero languages selected".
      final notifier = await pumpDialog(
        tester,
        searchInPali: true,
        searchInSinhala: false,
        available: const [ContentLanguage.pali, ContentLanguage.sinhala],
      );

      await tester.tap(find.text('Pali'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(notifier.languageCalls, isEmpty);
      // Selection is unchanged: still exactly Pali.
      expect(readToggle(tester).selected, {ContentLanguage.pali});
    },
  );

  testWidgets('edition with fewer than two languages hides the whole toggle', (
    tester,
  ) async {
    await pumpDialog(
      tester,
      searchInPali: true,
      searchInSinhala: true,
      available: const [ContentLanguage.pali], // single-language edition
    );

    expect(find.byType(SegmentedButton<ContentLanguage>), findsNothing);
    expect(find.text('LANGUAGE'), findsNothing);
  });

  group('scope tree names follow the Content Language', () {
    // Pali name with a cluster the conjunct transform changes; Sinhala name
    // differs, so each language shows a distinct row.
    const tree = [
      TipitakaTreeNode(
        nodeKey: 'dn',
        paliName: 'ධම්ම',
        sinhalaName: 'දම් නම',
        hierarchyLevel: 0,
        entryPageIndex: 0,
        entryIndexInPage: 0,
        parentNodeKey: null,
        contentFileId: null,
        childNodes: [],
      ),
    ];
    const both = [ContentLanguage.pali, ContentLanguage.sinhala];

    testWidgets('Sinhala shows the raw Sinhala name', (tester) async {
      await pumpDialog(
        tester,
        searchInPali: true,
        searchInSinhala: true,
        available: both,
        tree: tree,
      );

      expect(find.text('දම් නම'), findsOneWidget);
      expect(find.text('ධම්ම'), findsNothing);
    });

    testWidgets('Pali shows the Pali name through the conjunct transform', (
      tester,
    ) async {
      await pumpDialog(
        tester,
        searchInPali: true,
        searchInSinhala: true,
        available: both,
        reading: ContentLanguage.pali,
        tree: tree,
      );

      expect(
        find.text(beautifyPaliText('ධම්ම', PaliLetterOptions.defaults)),
        findsOneWidget,
      );
      expect(find.text('ධම්ම'), findsNothing);
      expect(find.text('දම් නම'), findsNothing);
    });
  });
}
