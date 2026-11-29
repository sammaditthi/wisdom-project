import 'package:flutter/foundation.dart' show VoidCallback;

import '../../../core/localization/l10n/app_localizations.dart';
import '../../providers/reader_unit_provider.dart' show ReaderStep;

/// Where a step button goes, named by the sutta it steps to.
typedef ReaderStepTarget = ({ReaderStep step, String name, VoidCallback onTap});

/// The tooltip of every step button, in the toolbar and after the text.
String stepTooltip(AppLocalizations l10n, ReaderStepTarget target) =>
    switch (target.step) {
      ReaderStep.previous => l10n.previousSutta(target.name),
      ReaderStep.next => l10n.nextSutta(target.name),
    };
