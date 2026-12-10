# Testing

How tests are organized, which layer a new test belongs in, and how CI runs them. For the commands that run all checks, see [`development.md`](development.md). The decision behind the layout is [ADR 0008](adr/0008-test-layout-and-ci-sharding.md).

## Layout

`test/` mirrors `lib/`. The test for `lib/<path>/<name>.dart` is `test/<path>/<name>_test.dart`. A large unit can have several files named after the topic they cover.

```text
lib/features/reanimationsfall/domain/schock.dart
  -> test/features/reanimationsfall/domain/schock_test.dart
lib/features/reanimationsfall/presentation/vorbehandlung_dialog.dart
  -> test/features/reanimationsfall/presentation/vorbehandlung_dialog_test.dart
lib/ui/layout/page_layout.dart
  -> test/ui/layout/page_layout_test.dart
lib/core/clock.dart
  -> test/core/ (fakes live in test/support/)
```

Beside the mirrored tests there are:

- `test/app_test.dart`: a few flows through the whole app (first start, navigation, one case from start to summary).
- `test/support/`: shared helpers and fakes.
- `tool/test/` (outside `test/`): unit tests of the Dart build tools under `tool/`, such as the service worker generator. `tool/test/<path>/<name>_test.dart` tests `tool/<path>/<name>.dart`. They are plain VM tests; they live outside `test/` because the Chrome test runner cannot load files under `tool/`. Run them with `just test-tool`.
- `e2e/` (outside `test/`): the end-to-end test of the web app; see [below](#end-to-end-test-of-the-web-app).

## Layers

Test a rule at the lowest layer that can observe it.

1. **Domain test** (`test/features/<feature>/domain/`). Plain Dart: build a `Reanimationsfall` with a `FakeClock`, call commands, assert on `snapshot()`. Use it for every rule about timing, phases, Protokoll, drugs, and Schocks. No widgets, no `pumpApp`.
2. **Widget test on a single page or dialog** (`test/features/<feature>/presentation/`, `test/ui/`). Pump the page or dialog with fakes and a prepared `Reanimationsfall`. Use it for what only the UI shows: labels, enabled buttons, layout at a given size, dialogs.
3. **Full-app flow** (`test/app_test.dart`). `pumpApp` from `test/support/app_harness.dart` starts the whole `HpCprApp`. Keep these few: they are the slowest and the most brittle. A new feature test goes here only when the navigation between pages is the thing under test.

Many existing presentation tests still drive the whole app through `pumpApp`, because they predate this layout. Moving them to a lower layer is a separate follow-up; do not copy the pattern into new tests when a page test can observe the rule.

## Fakes and helpers in `test/support/`

- `FakeClock`: controllable wall-clock and monotonic time. `advance` moves both; `advanceWallClockOnly` models a device clock jump.
- `FakeVibrator`: counts `vibrate` calls and reports a configurable `supported` flag.
- `FakeWakeLock`: records whether the wake lock is enabled and how often it was toggled.
- `app_harness.dart`: `setUpAppHarness` creates fresh fakes and an in-memory store before every test; `pumpApp`, `openDrawer`, `selectFromDrawer`, `startNow`, `openActions`, and the other flow helpers drive the app.
- `medikament_finders.dart`: finders for the two medication cards.
- `roboto_font.dart`: see below.

Put a new helper here as soon as a second test file needs it.

### Fonts

Widget tests render with the Ahem font by default, whose glyphs are much wider than Roboto. Tests that measure real text layout call `loadRobotoFont` (`setUpAll(loadRobotoFont)`, already part of `setUpAppHarness`). It loads the fonts from the Flutter SDK and therefore only works on the VM; on the web test runner it is a no-op, and the layout tests that need it are skipped there.

## Naming

Test descriptions use English verbs with the German domain nouns, as in [ADR 0001](adr/0001-german-domain-terms-in-code.md): `records an Adrenalin dose and runs the 3-5 minute window`, not `erfasst eine Gabe`. Strings the UI shows stay German inside finders and expectations.

## Independence

Every test file runs in its own isolate, and CI runs any subset of files in any order on separate machines. A test must therefore not rely on another test, on the file order, or on global state it did not set up itself (`PackageInfo` mocks, `SharedPreferences` mocks, loaded fonts, `LicenseRegistry`). Set such state up in `setUp` or `setUpAll` of the file that needs it.

## CI sharding

The `test` job in `.github/workflows/checks.yml` is a matrix. Each entry runs `just test --total-shards N --shard-index i`, or `just test-web` with the same arguments for the web entries. Flutter assigns whole test files to shards, so the split is by file count and is independent of layer or feature. The shard counts exist only in the matrix `include` list. The job `Tests passed` waits for all shards and fails unless every one succeeded; it is the single stable check that branch protection requires, whatever the number of shards.

On Chrome every test file is compiled and loaded separately, so many tiny files cost time there; group tests into a file per topic rather than one file per test. Locally, the unsharded Chrome run takes about 150 s; each of the three shards takes about 105 s.

The tool tests in `tool/test/` take a few seconds and are not sharded; CI runs them in the `Analyze and build web` job before the web build. The pre-push hook stays unsharded and runs `just check`, which includes `just test` and `just test-tool`.

### Reproducing a failing shard

Take the platform, total, and index from the failing job name, `Test (<platform> <index>/<total>)`, and run the same command inside the dev shell:

```bash
# Test (vm 1/2)
just test --total-shards 2 --shard-index 1

# Test (chrome 2/3)
just test-web --total-shards 3 --shard-index 2
```

If a shard fails only on its own, a test depends on state that another file used to set up; fix the test setup, not the shard layout.

## End-to-end test of the web app

`e2e/offline_web_app_test.dart` checks what only a real browser can show: the service worker, Cache Storage, and the update flow of the release build. It serves copies of a release web build under the Pages base path with `Cache-Control: max-age=600` (`tool/web/pages_server.dart`, which `just serve-web` uses as well) and drives headless Chromium through the `puppeteer` package (`e2e/support/app_browser.dart`). Each test starts its own server and a browser with a fresh profile. It covers:

- the app starts offline after the first visit;
- only our own service worker is registered;
- no request leaves our origin;
- font-fallback requests fail fast offline;
- a new version shows the update notice and "Jetzt neu starten" activates it.

The test waits on conditions in the page (first frame, worker in control, update waiting, text in the semantics tree) with a timeout, never on fixed sleeps. It skips the first-start dialogs by seeding their `shared_preferences` keys in `localStorage`.

Because it needs a release build, it lives outside `test/` and the test shards do not run it. CI runs it in the `Analyze and build web` job together with the web build. Locally, inside the dev shell (it uses `CHROME_EXECUTABLE`), `just e2e-web` builds the web release and runs it. Against an existing build, run `flutter test e2e` directly; `HP_WEB_BUILD=<dir>` points it at another build directory. The test does not change the build; it generates the worker into its own copies.
