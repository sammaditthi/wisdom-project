import 'package:dartz/dartz.dart' show Either, Unit;
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../domain/entities/failure.dart';

/// Waits for [save], a change to the person's bookmarks or read marks, and
/// shows a message if it fails. Returns whether it saved. Never shows the
/// failure's own text: that is English, and can name `notes.db`.
Future<bool> showIfSaveFails(
  BuildContext context,
  Future<Either<Failure, Unit>> save,
) async {
  // Both taken before the wait: the screen may be gone after it.
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);

  final result = await save;
  return result.fold((failure) {
    final message = switch (failure) {
      ReloadNeededFailure() => l10n.reloadAfterUpdate,
      _ => l10n.saveFailed,
    };
    // Hide first so repeated taps don't queue up.
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    return false;
  }, (_) => true);
}
