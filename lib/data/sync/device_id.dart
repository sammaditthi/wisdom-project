// Conditional export: native keeps the id in a file, which a web build
// cannot import. `dart.library.js_interop` is the web compile target.
export 'device_id_native.dart'
    if (dart.library.js_interop) 'device_id_web.dart';
