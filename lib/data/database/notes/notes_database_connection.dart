// Conditional export: native opens a file through dart:ffi, which a web build
// cannot import. `dart.library.js_interop` is the web compile target.
export 'notes_database_connection_native.dart'
    if (dart.library.js_interop) 'notes_database_connection_web.dart';
