import 'package:flutter/foundation.dart';

/// Home, with its Today card, and the Time tab in Settings: shown only in
/// the macOS app and in builds made with `--dart-define=ENABLE_HOME=true`
/// (the web dev deploy) while the feature is built. Web is ruled out of the
/// platform check because a browser on a Mac reports macOS too.
// TODO(vinaya-times): delete this flag, every check on it, and the
// ENABLE_HOME define in scripts/app/web/deploy.sh, when Home ships. Tests
// that see Home only by running as macOS never name the flag; they are
// listed under Tests in docs/todo/vinaya-times/vinaya-times-today-card-on-home.md.
bool get kEnableHome =>
    const bool.fromEnvironment('ENABLE_HOME') ||
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS);

/// The study space (bookmarks, read marks, highlights, notes, and their sync
/// to a Google Sheet): on only in the macOS app and in builds made with
/// `--dart-define=ENABLE_STUDY_SPACE=true` (the web dev deploy) while it is
/// built. Same platform check as [kEnableHome].
// TODO(study-space): delete this flag, every check on it, and the
// ENABLE_STUDY_SPACE define in scripts/app/web/deploy.sh, when it ships.
bool get kEnableStudySpace =>
    const bool.fromEnvironment('ENABLE_STUDY_SPACE') ||
    (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS);
