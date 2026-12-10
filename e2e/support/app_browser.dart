import 'dart:io';

import 'package:puppeteer/puppeteer.dart';

/// How long the browser may take for one step, such as a load or an update.
/// A whole test, including the first load on a cold CI runner, took under
/// 10 s in CI; this leaves at least three times that for a single step.
const stepTimeout = Duration(seconds: 30);

final _polling = Polling.interval(const Duration(milliseconds: 100));

/// Runs before every document: skips the first-start dialogs, which would
/// cover the start page, and records Flutter's first frame.
const _beforeEveryDocument = '''
() => {
  localStorage.setItem('flutter.rechtlicherHinweisAcknowledged', 'true');
  localStorage.setItem('flutter.tutorial_seen', 'true');
  window.__e2eFirstFrame = false;
  window.addEventListener('flutter-first-frame', () => {
    window.__e2eFirstFrame = true;
  });
}
''';

/// Searches the document, including shadow roots, for an element whose
/// text or accessible label is [text]. Flutter puts its semantics tree into
/// the DOM once semantics are enabled.
const _findByText = '''
(text) => {
  const visit = (root) => {
    for (const element of root.querySelectorAll('*')) {
      if (element.getAttribute('aria-label') === text ||
          (element.children.length === 0 && element.textContent === text)) {
        return element;
      }
      if (element.shadowRoot) {
        const found = visit(element.shadowRoot);
        if (found) return found;
      }
    }
    return null;
  };
  return visit(document);
}
''';

/// Starts a headless Chromium with a fresh profile.
///
/// Uses `CHROME_EXECUTABLE`, which the Nix dev shell sets, like
/// `flutter test --platform chrome`.
Future<Browser> launchBrowser() {
  final executable = Platform.environment['CHROME_EXECUTABLE'];
  if (executable == null || executable.isEmpty) {
    throw StateError(
      'CHROME_EXECUTABLE is not set; run the test inside the Nix dev shell.',
    );
  }
  return puppeteer.launch(
    executablePath: executable,
    // GitHub's Ubuntu runners forbid the user namespaces of the sandbox.
    noSandboxFlag: true,
    timeout: stepTimeout,
  );
}

/// A browser tab with the app.
class AppPage {
  AppPage._(this.page);

  static Future<AppPage> open(Browser browser) async {
    final page = await browser.newPage();
    page.defaultTimeout = stepTimeout;
    await page.evaluateOnNewDocument(_beforeEveryDocument);
    return AppPage._(page);
  }

  final Page page;

  /// Loads [url] and waits for Flutter's first frame.
  Future<void> load(Uri url) async {
    await page.goto(url.toString(), wait: Until.load, timeout: stepTimeout);
    await waitForFirstFrame();
  }

  /// Reloads the page and waits for Flutter's first frame.
  Future<void> reload() async {
    await page.reload(wait: Until.load, timeout: stepTimeout);
    await waitForFirstFrame();
  }

  Future<void> waitForFirstFrame() => _waitFor('window.__e2eFirstFrame');

  /// Waits until the service worker controls the page. The first worker
  /// only activates once its cache holds the complete build.
  Future<void> waitForServiceWorkerControl() =>
      _waitFor('navigator.serviceWorker.controller !== null');

  /// The script URL of the worker that controls the page, or null.
  Future<String?> get controllingWorker => page.evaluate<String?>(
    '() => navigator.serviceWorker.controller?.scriptURL ?? null',
  );

  /// The names of all Cache Storage caches of the origin.
  Future<List<String>> get cacheNames async =>
      List<String>.from(await page.evaluate<List>('() => caches.keys()'));

  /// The number of entries in the cache [name].
  Future<int> cacheSize(String name) => page.evaluate<int>(
    'async (name) => (await (await caches.open(name)).keys()).length',
    args: [name],
  );

  /// Asks the browser to look for a new service worker, as the app does when
  /// it returns to the foreground.
  Future<void> checkForUpdate() => page.evaluate<void>(
    'async () => (await navigator.serviceWorker.getRegistration()).update()',
  );

  /// Waits until `web/index.html` reports a waiting new version.
  Future<void> waitForUpdateWaiting() =>
      _waitFor('window.__hpUpdate && window.__hpUpdate.waiting === true');

  /// Turns on Flutter's semantics tree, so that UI text appears in the DOM.
  Future<void> enableSemantics() async {
    await _waitFor("document.querySelector('flt-semantics-placeholder')");
    await page.evaluate<void>(
      "() => document.querySelector('flt-semantics-placeholder').click()",
    );
  }

  /// Waits until the UI shows [text]. Needs [enableSemantics].
  Future<void> waitForText(String text) => page.waitForFunction(
    '(text) => ($_findByText)(text) !== null',
    args: [text],
    timeout: stepTimeout,
    polling: _polling,
  );

  /// Taps the UI element labeled [text]. Needs [enableSemantics].
  Future<void> tap(String text) => page.evaluate<void>(
    '(text) => ($_findByText)(text).click()',
    args: [text],
  );

  Future<void> _waitFor(String condition) => page.waitForFunction(
    '() => !!($condition)',
    timeout: stepTimeout,
    polling: _polling,
  );
}
