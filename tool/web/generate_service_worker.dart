/// Generates the offline service worker of the web app after
/// `flutter build web`.
///
/// Lists the files of the web build as the precache list, derives the cache
/// version from their content, and writes `<build>/service_worker.js` from
/// the template `tool/web/service_worker.js`. Fails if a core file is
/// missing.
///
/// Usage: dart run tool/web/generate_service_worker.dart [build/web]
library;

import 'dart:io';

import 'service_worker_generator.dart';

/// The template next to this script, independent of the working directory.
final File defaultTemplate = File.fromUri(
  Platform.script.resolve('service_worker.js'),
);

/// The result of [generateServiceWorker].
class GeneratedServiceWorker {
  const GeneratedServiceWorker({
    required this.file,
    required this.cacheVersion,
    required this.precache,
  });

  final File file;
  final String cacheVersion;
  final List<String> precache;

  /// The name of the Cache Storage cache the worker fills.
  String get cacheName => 'hp-cpr-$cacheVersion';
}

/// Writes `service_worker.js` into [buildDir] from [template].
GeneratedServiceWorker generateServiceWorker(
  Directory buildDir, {
  required File template,
}) {
  final bootstrap = File('${buildDir.path}/flutter_bootstrap.js');
  if (!File('${buildDir.path}/index.html').existsSync() ||
      !bootstrap.existsSync()) {
    throw ServiceWorkerGeneratorException(
      "No web build in ${buildDir.path}; run 'flutter build web' first.",
    );
  }

  final root = buildDir.absolute.path;
  final files = {
    for (final entity in Directory(root).listSync(recursive: true))
      if (entity is File)
        entity.path.substring(root.length + 1).replaceAll(r'\', '/'): entity,
  };

  final precache = precacheList(
    files.keys,
    usesSkwasm: usesSkwasmRenderer(bootstrap.readAsStringSync()),
  );
  requireCoreFiles(precache);
  final version = cacheVersion({
    for (final path in precache) path: files[path]!.readAsBytesSync(),
  });

  final worker = File('$root/$serviceWorkerFileName')
    ..writeAsStringSync(
      fillTemplate(
        template.readAsStringSync(),
        cacheVersion: version,
        precache: precache,
      ),
    );
  return GeneratedServiceWorker(
    file: worker,
    cacheVersion: version,
    precache: precache,
  );
}

void main(List<String> args) {
  if (args.length > 1) {
    stderr.writeln(
      'Usage: dart run tool/web/generate_service_worker.dart [build/web]',
    );
    exitCode = 64;
    return;
  }
  final buildDir = Directory(args.isEmpty ? 'build/web' : args.single);
  try {
    final worker = generateServiceWorker(buildDir, template: defaultTemplate);
    stdout.writeln(
      'Generated ${worker.file.path}: cache ${worker.cacheName}, '
      '${worker.precache.length} files.',
    );
  } on ServiceWorkerGeneratorException catch (error) {
    stderr.writeln('generate_service_worker: $error');
    exitCode = 1;
  }
}
