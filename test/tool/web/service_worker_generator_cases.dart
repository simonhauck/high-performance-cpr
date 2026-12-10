import 'package:flutter_test/flutter_test.dart';

import '../../../tool/web/service_worker_generator.dart';

/// A minimal build that contains every core file.
const _coreBuild = coreFiles;

/// Defines the tests; see service_worker_generator_test.dart.
void defineTests() {
  group('precacheList', () {
    test('lists every app file, sorted', () {
      expect(
        precacheList([
          'main.dart.js',
          'index.html',
          'assets/AssetManifest.bin',
          'canvaskit/canvaskit.wasm',
        ], usesSkwasm: false),
        [
          'assets/AssetManifest.bin',
          'canvaskit/canvaskit.wasm',
          'index.html',
          'main.dart.js',
        ],
      );
    });

    test('leaves out the service workers themselves', () {
      expect(
        precacheList([
          'index.html',
          'service_worker.js',
          'flutter_service_worker.js',
        ], usesSkwasm: false),
        ['index.html'],
      );
    });

    test('leaves out build metadata and debug symbols', () {
      expect(
        precacheList([
          'main.dart.js',
          '.last_build_id',
          'main.dart.js.map',
          'canvaskit/canvaskit.js.symbols',
          'canvaskit/chromium/canvaskit.js.symbols',
        ], usesSkwasm: false),
        ['main.dart.js'],
      );
    });

    test('leaves out the skwasm and wimp renderers of a JS build', () {
      expect(
        precacheList([
          'canvaskit/canvaskit.wasm',
          'canvaskit/skwasm.js',
          'canvaskit/skwasm.wasm',
          'canvaskit/skwasm_heavy.wasm',
          'canvaskit/wimp.js',
          'canvaskit/wimp.wasm',
        ], usesSkwasm: false),
        ['canvaskit/canvaskit.wasm'],
      );
    });

    test('keeps the skwasm and wimp renderers of a wasm build', () {
      expect(
        precacheList([
          'canvaskit/skwasm.wasm',
          'canvaskit/wimp.wasm',
        ], usesSkwasm: true),
        ['canvaskit/skwasm.wasm', 'canvaskit/wimp.wasm'],
      );
    });
  });

  group('usesSkwasmRenderer', () {
    test('detects a wasm build from flutter_bootstrap.js', () {
      expect(
        usesSkwasmRenderer(
          '_flutter.buildConfig = {"builds":[{"renderer":"skwasm"}]};',
        ),
        isTrue,
      );
      expect(
        usesSkwasmRenderer(
          '_flutter.buildConfig = {"builds":[{"renderer":"canvaskit"}]};',
        ),
        isFalse,
      );
    });
  });

  group('requireCoreFiles', () {
    test('accepts a build with every core file', () {
      expect(() => requireCoreFiles(_coreBuild), returnsNormally);
    });

    test('fails when main.dart.js is missing', () {
      expect(
        () => requireCoreFiles(_coreBuild.where((f) => f != 'main.dart.js')),
        throwsA(
          isA<ServiceWorkerGeneratorException>().having(
            (e) => e.message,
            'message',
            contains('main.dart.js is missing'),
          ),
        ),
      );
    });

    test('fails when the bundled Roboto font is missing', () {
      expect(
        () => requireCoreFiles(
          _coreBuild.where((f) => !f.endsWith('Roboto-Regular.ttf')),
        ),
        throwsA(
          isA<ServiceWorkerGeneratorException>().having(
            (e) => e.message,
            'message',
            contains('assets/assets/fonts/Roboto-Regular.ttf'),
          ),
        ),
      );
    });
  });

  group('cacheVersion', () {
    final files = {
      'index.html': '<html></html>'.codeUnits,
      'main.dart.js': 'main();'.codeUnits,
    };

    test('is 16 hex digits', () {
      expect(cacheVersion(files), matches(RegExp(r'^[0-9a-f]{16}$')));
    });

    test('same content gives the same version', () {
      expect(
        cacheVersion(files),
        cacheVersion({
          'index.html': '<html></html>'.codeUnits,
          'main.dart.js': 'main();'.codeUnits,
        }),
      );
    });

    test('does not depend on the order the files are listed in', () {
      expect(
        cacheVersion(files),
        cacheVersion(Map.fromEntries(files.entries.toList().reversed)),
      );
    });

    test('changed file gives a new version', () {
      expect(
        cacheVersion({...files, 'main.dart.js': 'main(); // v2'.codeUnits}),
        isNot(cacheVersion(files)),
      );
    });

    test('added file gives a new version', () {
      expect(
        cacheVersion({...files, 'version.json': '{}'.codeUnits}),
        isNot(cacheVersion(files)),
      );
    });

    test('renamed file gives a new version', () {
      expect(
        cacheVersion({
          'index.html': files['index.html']!,
          'app.dart.js': files['main.dart.js']!,
        }),
        isNot(cacheVersion(files)),
      );
    });
  });

  group('fillTemplate', () {
    const template =
        "const CACHE_NAME = 'hp-cpr-__HP_CACHE_VERSION__';\n"
        'const PRECACHE = __HP_PRECACHE__;\n';

    test('fills in the cache version and the precache list', () {
      expect(
        fillTemplate(
          template,
          cacheVersion: '0123456789abcdef',
          precache: ['index.html', 'assets/a&b.json'],
        ),
        "const CACHE_NAME = 'hp-cpr-0123456789abcdef';\n"
        'const PRECACHE = ["index.html","assets/a&b.json"];\n',
      );
    });

    test('fails when the template lacks a placeholder', () {
      expect(
        () => fillTemplate(
          'const PRECACHE = __HP_PRECACHE__;',
          cacheVersion: '0123456789abcdef',
          precache: const [],
        ),
        throwsA(isA<ServiceWorkerGeneratorException>()),
      );
    });

    test('fails when the template has an unknown placeholder', () {
      expect(
        () => fillTemplate(
          '${template}const OTHER = __HP_OTHER__;',
          cacheVersion: '0123456789abcdef',
          precache: const [],
        ),
        throwsA(
          isA<ServiceWorkerGeneratorException>().having(
            (e) => e.message,
            'message',
            contains('__HP_OTHER__'),
          ),
        ),
      );
    });
  });
}
