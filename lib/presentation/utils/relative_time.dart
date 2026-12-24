import 'package:material_ui/material_ui.dart';

import '../../core/localization/l10n/app_localizations.dart';

/// "Just now" / "5 minutes ago" / "Yesterday" / "3 days ago", falling back
/// to a short date once it's a week old. Localised via ARB plurals.
String relativeTime(BuildContext context, DateTime time) {
  final l10n = AppLocalizations.of(context);
  final now = DateTime.now();
  final elapsed = now.difference(time);

  if (elapsed.inMinutes < 1) return l10n.relativeTimeJustNow;
  if (elapsed.inMinutes < 60) {
    return l10n.relativeTimeMinutesAgo(elapsed.inMinutes);
  }
  if (elapsed.inHours < 24) return l10n.relativeTimeHoursAgo(elapsed.inHours);

  // Calendar-day distance for the day-granularity labels, so "yesterday
  // evening" reads as Yesterday even if fewer than 48 hours have passed.
  final today = DateTime(now.year, now.month, now.day);
  final thatDay = DateTime(time.year, time.month, time.day);
  final days = today.difference(thatDay).inDays;
  if (days <= 1) return l10n.relativeTimeYesterday;
  if (days < 7) return l10n.relativeTimeDaysAgo(days);
  return MaterialLocalizations.of(context).formatShortDate(time);
}
