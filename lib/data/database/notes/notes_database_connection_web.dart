import 'package:drift/drift.dart';

import '../web_database_installer.dart';

/// `notes` in OPFS, opened with the content databases' storage mode, which
/// holds a browser lock for each query and each whole transaction, so two tabs
/// never write at once.
Future<DatabaseConnection> openNotesConnection() =>
    WebDatabaseInstaller.instance.openDeviceDatabase('notes');
