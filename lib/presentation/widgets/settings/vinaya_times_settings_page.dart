import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/vinaya_times/city.dart';
import '../../../domain/entities/vinaya_times/dawn_method.dart';
import '../../providers/vinaya_times_provider.dart';
import '../common/vinaya_times_labels.dart';
import 'settings_row.dart';

/// Settings → Time: the city and the dawn method behind the Today
/// card, each option shown with the time it gives, and the correction of the
/// next uposatha's date.
class VinayaTimesSettingsPage extends ConsumerWidget {
  const VinayaTimesSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final city = ref.watch(vinayaTimesCityProvider);
    final method = ref.watch(dawnMethodProvider);
    final sunTimes = ref.watch(sunTimesRepositoryProvider);

    // Watched so the times roll over with the day while the dialog is open.
    final today = City.dayAt(ref.watch(minuteClockProvider));
    final tomorrow = today.add(const Duration(days: 1));

    return ListView(
      padding: const EdgeInsets.fromLTRB(settingsGutter, 0, settingsGutter, 24),
      children: [
        // The tab is named just "Time", which could read as a clock setting.
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SettingsProse(l10n.vinayaTimesIntro),
        ),
        // TODO(vinaya-times): tell the user how the times are worked out:
        // from the city's one fixed point, so not exact to the second where
        // they are, and midday is rounded down to the minute to stay safe.
        SettingsSection(
          title: l10n.vinayaTimesLocation,
          hint: l10n.vinayaTimesLocationHint,
          children: [
            for (final option in City.values)
              SettingsRow(
                label: option.label(l10n),
                onTap: () =>
                    ref.read(vinayaTimesCityProvider.notifier).choose(option),
                trailing: _Choice(
                  value: l10n.vinayaTimesMiddayAt(
                    clockTime(sunTimes.sunDay(today, option, method).midday),
                  ),
                  selected: option == city,
                ),
                showDivider: option != City.values.last,
              ),
          ],
        ),
        SettingsSection(
          title: l10n.vinayaTimesDawn,
          hint: l10n.vinayaTimesDawnHint(city.label(l10n)),
          children: [
            for (final option in DawnMethod.values)
              SettingsRow(
                label: option.label(l10n),
                hint: option.rule(l10n),
                onTap: () =>
                    ref.read(dawnMethodProvider.notifier).choose(option),
                trailing: _Choice(
                  value: clockTime(
                    sunTimes.sunDay(tomorrow, city, option).dawn,
                  ),
                  selected: option == method,
                ),
                showDivider: option != DawnMethod.values.last,
              ),
          ],
        ),
        const SizedBox(height: 20),
        _Summary(
          title: l10n.vinayaTimesSummaryTitle(city.label(l10n)),
          midday: l10n.vinayaTimesMiddayAt(
            clockTime(sunTimes.sunDay(today, city, method).midday),
          ),
          vikala: l10n.vinayaTimesSummaryVikala(
            clockTime(sunTimes.sunDay(tomorrow, city, method).dawn),
          ),
        ),
        const SizedBox(height: 12),
        const _UposathaCorrection(),
        SettingsProse(l10n.vinayaTimesCalendarNote),
      ],
    );
  }
}

/// A pick-one row's trailing end: the time the option gives, and a tick on
/// the chosen one. Read out as a radio button with the row's label.
class _Choice extends StatelessWidget {
  const _Choice({required this.value, required this.selected});

  final String value;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: context.typography.menuSectionLabel.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 12),
          // Kept when empty, so the times stay in one column.
          SizedBox(
            width: 20,
            child: selected
                ? Icon(Icons.check, size: 20, color: colors.onPrimaryContainer)
                : null,
          ),
        ],
      ),
    );
  }
}

/// What the two choices above come to for today.
class _Summary extends StatelessWidget {
  const _Summary({
    required this.title,
    required this.midday,
    required this.vikala,
  });

  final String title;
  final String midday;
  final String vikala;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final typography = context.typography;
    final value = typography.resultTitle.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: typography.menuSectionLabel),
          const SizedBox(height: 6),
          Wrap(
            spacing: 24,
            runSpacing: 4,
            children: [
              Text(midday, style: value),
              Text(vikala, style: value),
            ],
          ),
        ],
      ),
    );
  }
}

/// The next uposatha's date, and buttons for when the user's monastery keeps
/// another day.
class _UposathaCorrection extends ConsumerStatefulWidget {
  const _UposathaCorrection();

  @override
  ConsumerState<_UposathaCorrection> createState() =>
      _UposathaCorrectionState();
}

class _UposathaCorrectionState extends ConsumerState<_UposathaCorrection> {
  static const _id = 'uposatha-correction';

  /// The fortnight whose uposatha this shows; null past the calendar's end.
  int? _number;

  @override
  void initState() {
    super.initState();
    // Kept in the dialog's own page storage, so the row stays on one uposatha
    // until Settings closes or Reset is pressed: through a scroll, a change of
    // tab, or a move that puts the date in the past, where the opposite button
    // must still undo it.
    final saved = PageStorage.of(context).readState(context, identifier: _id);
    _show(saved as int? ?? _nextNumber());
  }

  void _show(int? number) {
    _number = number;
    PageStorage.of(context).writeState(context, number, identifier: _id);
  }

  /// The number of the uposatha on the Today card.
  int? _nextNumber() {
    final next = ref.read(vinayaTimesProvider).nextUposatha;
    if (next == null) return null;
    return ref.read(uposathaCalendarProvider).days.indexOf(next) + 1;
  }

  /// After a reset there is nothing to undo, so the row moves on to the
  /// uposatha now on the Today card. The corrections change at once; only the
  /// save waits.
  void _reset() {
    ref.read(uposathaCorrectionsProvider.notifier).reset();
    setState(() => _show(_nextNumber()));
  }

  @override
  Widget build(BuildContext context) {
    final days = ref.watch(uposathaCalendarProvider).days;
    final corrections = ref.watch(uposathaCorrectionsProvider);
    final number = _number;
    if (number == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(uposathaCorrectionsProvider.notifier);
    final date = DateFormat(
      l10n.vinayaTimesDatePattern,
      l10n.localeName,
    ).format(days[number - 1].date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Live, so a screen reader says the new date after a press. The flag
          // only works on the node that holds the text, so this is that node
          // and the row makes none of its own.
          Semantics(
            container: true,
            liveRegion: true,
            child: SettingsRow(
              label: l10n.vinayaTimesNextUposatha(date),
              hint: l10n.vinayaTimesCorrectionHint,
              showDivider: false,
              mergeSemantics: false,
            ),
          ),
          // Under the label, not at the row's end: three buttons don't fit
          // beside it on a phone.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: corrections[number] == -1
                    ? null
                    : () => notifier.move(number, -1),
                child: Text(l10n.vinayaTimesDayEarlier),
              ),
              OutlinedButton(
                onPressed: corrections[number] == 1
                    ? null
                    : () => notifier.move(number, 1),
                child: Text(l10n.vinayaTimesDayLater),
              ),
              TextButton(
                onPressed: corrections.isEmpty ? null : _reset,
                child: Text(l10n.reset),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
