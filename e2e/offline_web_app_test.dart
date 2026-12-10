// End-to-end tests of the offline web app in a real Chromium.
//
// They need a release web build, so `flutter test` does not run them. Run:
//
//   flutter build web --release --no-web-resources-cdn --base-href /high-performance-cpr/
//   flutter test e2e
//
// HP_WEB_BUILD points at another build directory (default: build/web).
@Timeout(Duration(minutes: 5))
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:puppeteer/puppeteer.dart';

import '../tool/web/generate_service_worker.dart';
import 'support/app_browser.dart';
import 'support/pages_server.dart';

/// Appended to main.dart.js to publish a second version of the build.
const _secondReleaseMarker = '// e2e: second release';

late Directory _workDir;
late String _basePath;
late Directory _firstRelease;
late Directory _secondRelease;
late GeneratedServiceWorker _firstWorker;
late GeneratedServiceWorker _secondWorker;

void main() {
  setUpAll(() async {
    final build = Directory(
      Platform.environment['HP_WEB_BUILD'] ?? 'build/web',
    );
    final index = File('${build.path}/index.html');
    if (!index.existsSync()) {
      fail(
        'No web build in ${build.path}. Run '
        "'flutter build web --release --no-web-resources-cdn "
        "--base-href /high-performance-cpr/' first.",
      );
    }
    _basePath = RegExp(r'<base href="([^"]+)"')
        .firstMatch(index.readAsStringSync())![1]!;

    // Work on copies, so the tests neither change the build nor depend on
    // whether its worker was generated already.
    _workDir = await Directory.systemTemp.createTemp('hp-cpr-e2e-');
    final template = File('tool/web/service_worker.js');
    _firstRelease = await _copy(build, '${_workDir.path}/first');
    _firstWorker = generateServiceWorker(_firstRelease, template: template);
    _secondRelease = await _copy(build, '${_workDir.path}/second');
    File('${_secondRelease.path}/main.dart.js')
        .writeAsStringSync('\n$_secondReleaseMarker\n', mode: FileMode.append);
    _secondWorker = generateServiceWorker(_secondRelease, template: template);
  });

  tearDownAll(() async {
    await _workDir.delete(recursive: true);
  });

  late PagesServer server;
  late Browser browser;
  late AppPage app;

  setUp(() async {
    server = await PagesServer.start(root: _firstRelease, basePath: _basePath);
    browser = await launchBrowser();
    app = await AppPage.open(browser);
  });

  tearDown(() async {
    await browser.close();
    await server.stop();
  });

  test('the app starts offline after the first visit', () async {
    await app.load(server.appUrl);
    await app.waitForServiceWorkerControl();
    expect(await app.cacheNames, [_firstWorker.cacheName]);
    expect(
      await app.cacheSize(_firstWorker.cacheName),
      _firstWorker.precache.length,
    );

    await server.stop();
    await app.reload();

    expect(await app.controllingWorker, endsWith('/service_worker.js'));
  });

  test('only our own service worker is registered', () async {
    await app.load(server.appUrl);
    await app.waitForServiceWorkerControl();

    final scripts = await app.page.evaluate<List>(
      '() => navigator.serviceWorker.getRegistrations().then((registrations) => '
      'registrations.map((r) => (r.active || r.waiting || r.installing).scriptURL))',
    );
    expect(scripts, [server.appUrl.resolve('service_worker.js').toString()]);
  });

  test('no request leaves our origin', () async {
    final requests = <String>[];
    app.page.onRequest.listen((request) => requests.add(request.url));

    await app.load(server.appUrl);
    await app.waitForServiceWorkerControl();

    final origin = server.appUrl.origin;
    final foreign = requests.where((url) {
      final uri = Uri.parse(url);
      if (uri.scheme == 'data' || uri.scheme == 'blob') return false;
      return uri.origin != origin;
    });
    expect(requests, isNotEmpty);
    expect(foreign, isEmpty);
  });

  test('font-fallback requests fail fast offline', () async {
    await app.load(server.appUrl);
    await app.waitForServiceWorkerControl();
    await server.stop();

    final result = await app.page.evaluate<Map>('''
      async () => {
        const start = performance.now();
        const response = await fetch('font-fallback/missing-glyph.ttf');
        const cached = [];
        for (const name of await caches.keys()) {
          const cache = await caches.open(name);
          for (const request of await cache.keys()) {
            if (request.url.includes('font-fallback')) cached.push(request.url);
          }
        }
        return {status: response.status, ms: performance.now() - start, cached};
      }
    ''');

    expect(result['status'], 404);
    expect(result['ms'], lessThan(1000));
    expect(result['cached'], isEmpty);
  });

  test('a new version shows the update notice and "Jetzt neu starten" activates it', () async {
    expect(_secondWorker.cacheName, isNot(_firstWorker.cacheName));
    await app.load(server.appUrl);
    await app.waitForServiceWorkerControl();
    await app.enableSemantics();

    server.root = _secondRelease;
    await app.checkForUpdate();
    await app.waitForUpdateWaiting();

    expect(
      await app.cacheNames,
      unorderedEquals([_firstWorker.cacheName, _secondWorker.cacheName]),
    );
    await app.waitForText('Neue Version verfügbar');

    final reloaded = app.page.waitForNavigation(
      wait: Until.load,
      timeout: stepTimeout,
    );
    await app.tap('Jetzt neu starten');
    await reloaded;
    await app.waitForFirstFrame();

    expect(await app.cacheNames, [_secondWorker.cacheName]);
    expect(
      await app.page.evaluate<bool>('() => window.__hpUpdate.waiting'),
      isFalse,
    );
    expect(
      await app.page.evaluate<String>(
        "() => fetch('main.dart.js').then((response) => response.text())",
      ),
      contains(_secondReleaseMarker),
    );
  });
}

Future<Directory> _copy(Directory source, String target) async {
  await Directory(target).create(recursive: true);
  final result = await Process.run('cp', ['-R', '${source.path}/.', target]);
  if (result.exitCode != 0) {
    throw StateError('Copying ${source.path} failed: ${result.stderr}');
  }
  return Directory(target);
}
