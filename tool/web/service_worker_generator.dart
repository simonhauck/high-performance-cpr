/// Turns a `flutter build web` output into the precache list and cache
/// version of the offline service worker, and fills them into the worker
/// template `tool/web/service_worker.js`.
///
/// Pure functions without file access, so they can be tested directly;
/// `generate_service_worker.dart` reads the build and writes the worker.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

/// File name of the generated worker inside the web build.
const serviceWorkerFileName = 'service_worker.js';

/// Files the app cannot start without. Generating fails if one is missing.
const coreFiles = [
  'index.html',
  'main.dart.js',
  'flutter_bootstrap.js',
  'manifest.json',
  'canvaskit/canvaskit.js',
  'canvaskit/canvaskit.wasm',
  'canvaskit/chromium/canvaskit.js',
  'canvaskit/chromium/canvaskit.wasm',
  'assets/FontManifest.json',
  'assets/assets/fonts/Roboto-Regular.ttf',
];

const _cacheVersionPlaceholder = '__HP_CACHE_VERSION__';
const _precachePlaceholder = '__HP_PRECACHE__';

/// A web build or worker template that cannot become a working worker.
class ServiceWorkerGeneratorException implements Exception {
  const ServiceWorkerGeneratorException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Whether the build loads the skwasm renderer, that is, whether it is a
/// `--wasm` build. Reads the content of `flutter_bootstrap.js`.
bool usesSkwasmRenderer(String flutterBootstrapJs) =>
    flutterBootstrapJs.contains('"renderer":"skwasm"');

/// Every file of the build the app may load, sorted by code unit.
///
/// [buildFiles] are paths relative to the build directory with `/` as
/// separator. Leaves out the workers themselves, build metadata, debug
/// symbols, and, unless [usesSkwasm], the skwasm and wimp renderers that
/// only a `--wasm` build loads.
List<String> precacheList(
  Iterable<String> buildFiles, {
  required bool usesSkwasm,
}) {
  bool isPrecached(String path) {
    if (path == serviceWorkerFileName) return false;
    if (path == 'flutter_service_worker.js') return false;
    if (path == '.last_build_id') return false;
    if (path.endsWith('.map') || path.endsWith('.symbols')) return false;
    if (!usesSkwasm &&
        (path.startsWith('canvaskit/skwasm') ||
            path.startsWith('canvaskit/wimp'))) {
      return false;
    }
    return true;
  }

  return buildFiles.where(isPrecached).toList()..sort();
}

/// Throws a [ServiceWorkerGeneratorException] naming the first core file
/// that is not in [precache].
void requireCoreFiles(Iterable<String> precache) {
  final present = precache.toSet();
  for (final file in coreFiles) {
    if (!present.contains(file)) {
      throw ServiceWorkerGeneratorException(
        'Core file $file is missing from the web build. '
        "Run 'flutter build web' first.",
      );
    }
  }
}

/// A 16-digit hex version derived from the paths and contents of [files].
///
/// The same files give the same version in any order; a changed, added,
/// removed, or renamed file gives a new one.
String cacheVersion(Map<String, List<int>> files) {
  final paths = files.keys.toList()..sort();
  final listing = StringBuffer();
  for (final path in paths) {
    listing.write('${sha256.convert(files[path]!)}  $path\n');
  }
  return sha256
      .convert(utf8.encode(listing.toString()))
      .toString()
      .substring(0, 16);
}

/// Fills [cacheVersion] and [precache] into the worker [template].
///
/// Throws a [ServiceWorkerGeneratorException] if the template lacks a
/// placeholder or still contains one afterwards.
String fillTemplate(
  String template, {
  required String cacheVersion,
  required List<String> precache,
}) {
  for (final placeholder in [_cacheVersionPlaceholder, _precachePlaceholder]) {
    if (!template.contains(placeholder)) {
      throw ServiceWorkerGeneratorException(
        'The service worker template has no $placeholder.',
      );
    }
  }
  final worker = template
      .replaceAll(_cacheVersionPlaceholder, cacheVersion)
      .replaceAll(_precachePlaceholder, jsonEncode(precache));
  final leftover = RegExp(r'__HP_[A-Z_]+__').firstMatch(worker);
  if (leftover != null) {
    throw ServiceWorkerGeneratorException(
      'The service worker template has an unknown placeholder '
      '${leftover[0]}.',
    );
  }
  return worker;
}
