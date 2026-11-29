import 'dart:io';

import 'package:flutter/services.dart';

/// Serves the bundled assets from disk so loading completes in fake time.
class DiskAssetBundle extends CachingAssetBundle {
  // The default loadString decodes large assets in an isolate, which never
  // completes in fake time.
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();

  @override
  Future<ByteData> load(String key) async {
    final bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(bytes);
  }
}
