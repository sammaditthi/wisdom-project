/// Settings → Time: the row that corrects the next uposatha's date
/// (`docs/todo/vinaya-times/`, *The correction*). What a correction does to
/// the dates is tested with the calendar and its provider; here only that
/// Reset gives every one back.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:the_wisdom_project/core/localization/app_localizations_delegates.dart';
import 'package:the_wisdom_project/core/localization/l10n/app_localizations.dart';
import 'package:the_wisdom_project/core/storage/storage_keys.dart';
import 'package:the_wisdom_project/core/theme/app_theme.dart';
import 'package:the_wisdom_project/domain/entities/vinaya_times/uposatha_calendar.dart';
import 'package:the_wisdom_project/domain/entities/vinaya_times/uposatha_day.dart';
import 'package:the_wisdom_project/presentation/providers/vinaya_times_provider.dart';
import 'package:the_wisdom_project/presentation/widgets/settings/settings_dialog.dart';
import 'package:the_wisdom_project/presentation/widgets/settings/settings_tab.dart';
import 'package:the_wisdom_project/presentation/widgets/settings/vinaya_times_settings_page.dart';

import '../../../helpers/fake_key_value_store.dart';
import '../../../helpers/pump_app.dart';
import '../../../helpers/stopped_clock.dart';
import '../../../helpers/test_view.dart';

void main() {
  const earlier = 'A day earlier';
  const later = 'A day later';
  const reset = 'Reset';

  // The Time tab is there only with Home, so these run as macOS (kEnableHome).
  final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

  /// Scrolls the page to its end, where the row is.
  Future<void> scrollToRow(WidgetTester tester) async {
    await tester.drag(
      find.descendant(
        of: find.byType(VinayaTimesSettingsPage),
        matching: find.byType(ListView),
      ),
      const Offset(0, -3000),
    );
    await tester.pumpAndSettle();
  }

  /// Opens Settings on the Time tab, in a real dialog: the row remembers its
  /// uposatha for as long as the dialog's route lives. The clock stands at
  /// 11:30 on [day] in Sri Lanka, well after aruṇa. Pass [store] to keep the
  /// saved corrections across a restart.
  Future<ProviderContainer> openSettings(
    WidgetTester tester, {
    required DateTime day,
    Locale locale = const Locale('en'),
    Size window = const Size(1024, 800),
    InMemoryKeyValueStore? store,
  }) async {
    tester.useWindow(window);
    final container = createTestContainer(
      keyValueStore: store,
      overrides: [
        minuteClockProvider.overrideWith(
          (ref) => StoppedClock(day.add(const Duration(hours: 6))),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => SettingsDialog.show(
                  context,
                  initial: SettingsTab.vinayaTimes,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await scrollToRow(tester);
    return container;
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<void> reopenSettings(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(SettingsDialog))).pop();
    await tester.pumpAndSettle();
    await press(tester, 'open');
    await scrollToRow(tester);
  }

  bool isEnabled(WidgetTester tester, String label) => tester
      .widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text(label),
          matching: find.bySubtype<ButtonStyleButton>(),
        ),
      )
      .enabled;

  testWidgets('a press moves the date by a day, and only the presses that can '
      'do something are offered', (tester) async {
    await openSettings(tester, day: DateTime.utc(2026, 12, 1));
    expect(find.text('Next uposatha: Wed 9 Dec'), findsOneWidget);
    expect(isEnabled(tester, earlier), isTrue);
    expect(isEnabled(tester, later), isTrue);
    expect(isEnabled(tester, reset), isFalse);

    await press(tester, earlier);
    expect(find.text('Next uposatha: Tue 8 Dec'), findsOneWidget);
    expect(isEnabled(tester, earlier), isFalse);
    expect(isEnabled(tester, reset), isTrue);

    // The opposite press undoes it; a second one goes a day past.
    await press(tester, later);
    expect(find.text('Next uposatha: Wed 9 Dec'), findsOneWidget);
    expect(isEnabled(tester, reset), isFalse);
    await press(tester, later);
    expect(find.text('Next uposatha: Thu 10 Dec'), findsOneWidget);
    expect(isEnabled(tester, later), isFalse);

    await press(tester, reset);
    expect(find.text('Next uposatha: Wed 9 Dec'), findsOneWidget);
    expect(isEnabled(tester, later), isTrue);
    expect(isEnabled(tester, reset), isFalse);
  }, variant: macOS);

  testWidgets('a screen reader is told the new date', (tester) async {
    final handle = tester.ensureSemantics();
    await openSettings(tester, day: DateTime.utc(2026, 12, 1));
    await press(tester, earlier);

    // The live flag and the date must be on the same node.
    const date = 'Next uposatha: Tue 8 Dec';
    final node = tester.getSemantics(find.text(date));
    expect(node.label, startsWith(date));
    expect(node.flagsCollection.isLiveRegion, isTrue);
    handle.dispose();
  }, variant: macOS);

  testWidgets('the row stays on its uposatha when a press puts it in the past, '
      'through a change of tab, until Settings closes', (tester) async {
    // On the uposatha itself, a day earlier is yesterday.
    await openSettings(tester, day: DateTime.utc(2026, 12, 9));
    await press(tester, earlier);
    expect(find.text('Next uposatha: Tue 8 Dec'), findsOneWidget);

    await press(tester, 'Anumodanā');
    expect(find.textContaining('Next uposatha'), findsNothing);
    await press(tester, 'Time');
    await scrollToRow(tester);
    expect(find.text('Next uposatha: Tue 8 Dec'), findsOneWidget);

    await reopenSettings(tester);
    expect(find.text('Next uposatha: Wed 23 Dec'), findsOneWidget);
  }, variant: macOS);

  testWidgets('after Reset the row moves on to the next uposatha, and stays '
      'there through a change of tab', (tester) async {
    // On 10 Dec, a day later on the full moon of 24 Dec moves the new moon of
    // 9 Dec to today, so Settings opened again shows today's uposatha.
    await openSettings(tester, day: DateTime.utc(2026, 12, 10));
    await press(tester, later);
    await reopenSettings(tester);
    expect(find.text('Next uposatha: Thu 10 Dec'), findsOneWidget);

    // Reset puts it back on 9 Dec, yesterday, and leaves nothing to undo.
    await press(tester, reset);
    expect(find.text('Next uposatha: Thu 24 Dec'), findsOneWidget);
    expect(isEnabled(tester, earlier), isTrue);
    expect(isEnabled(tester, later), isTrue);
    expect(isEnabled(tester, reset), isFalse);

    await press(tester, 'Anumodanā');
    await press(tester, 'Time');
    await scrollToRow(tester);
    expect(find.text('Next uposatha: Thu 24 Dec'), findsOneWidget);
  }, variant: macOS);

  testWidgets('Reset gives back every built-in date, on the card too, with '
      'nothing saved to bring a correction back after a restart', (
    tester,
  ) async {
    final builtIn = UposathaCalendar().days;
    final store = InMemoryKeyValueStore();
    final day = DateTime.utc(2026, 12, 10);
    final container = await openSettings(tester, day: day, store: store);
    List<UposathaDay> dates() => container.read(uposathaCalendarProvider).days;
    // Held open, as the Today card holds it.
    final card = container.listen(vinayaTimesProvider, (_, __) {});
    final cardBefore = card.read();

    for (final move in [earlier, later]) {
      await press(tester, move);
      // The press must move something, or the checks after Reset prove
      // nothing.
      expect(dates(), isNot(builtIn), reason: move);
      expect(card.read(), isNot(cardBefore), reason: move);

      await press(tester, reset);
      expect(dates(), builtIn, reason: move);
      expect(card.read(), cardBefore, reason: move);
      expect(
        store.getString(StorageKeys.vinayaTimesUposathaCorrections),
        isNull,
        reason: move,
      );
    }

    // A restart: the old app and its dialog go first.
    await tester.pumpWidget(const SizedBox());
    final restarted = await openSettings(tester, day: day, store: store);
    expect(restarted.read(uposathaCalendarProvider).days, builtIn);
    expect(find.text('Next uposatha: Thu 24 Dec'), findsOneWidget);
    expect(isEnabled(tester, reset), isFalse);
  }, variant: macOS);

  testWidgets('past the end of the calendar there is nothing to correct', (
    tester,
  ) async {
    await openSettings(tester, day: DateTime.utc(2099, 12, 28));
    final l10n = AppLocalizations.of(
      tester.element(find.byType(SettingsDialog)),
    );
    // The line under the row, so the row is missing and not just out of sight.
    expect(find.text(l10n.vinayaTimesCalendarNote), findsOneWidget);
    expect(find.textContaining('Next uposatha'), findsNothing);
    expect(find.text(earlier), findsNothing);
  }, variant: macOS);

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      // An overflow throws, which fails the test.
      await openSettings(
        tester,
        day: DateTime.utc(2026, 12, 1),
        locale: locale,
        window: const Size(320, 700),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(SettingsDialog)),
      );
      expect(find.text(l10n.vinayaTimesDayEarlier), findsOneWidget);
      expect(find.text(l10n.vinayaTimesDayLater), findsOneWidget);
    }, variant: macOS);
  }
}
