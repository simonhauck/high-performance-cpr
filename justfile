# Builds and checks of the HP-CPR app. Run `just --list` for every recipe.
# Recipes stay plain command lists; anything with logic lives in Dart under tool/.

set shell := ["bash", "-euo", "pipefail", "-c"]

# List the recipes
default:
    @just --list

# Format check, analyze, VM tests, and tool tests (what the pre-push hook runs)
[group('check')]
check: format-check analyze test test-tool

# Format all Dart sources
[group('check')]
format:
    dart format lib test tool e2e

# Fail if any Dart source is not formatted
[group('check')]
format-check:
    dart format --output=none --set-exit-if-changed lib test tool e2e

# Static analysis
[group('check')]
analyze:
    flutter analyze

# VM tests; extra args go to flutter test (a file, a folder, --name "...")
[group('check')]
[positional-arguments]
test *args:
    flutter test "$@"

# Chrome tests; extra args go to flutter test --platform chrome
[group('check')]
[positional-arguments]
test-web *args:
    flutter test --platform chrome "$@"

# Unit tests of the build tools under tool/
[group('check')]
[positional-arguments]
test-tool *args:
    flutter test tool/test "$@"

# Build the web release, then test it offline end to end in headless Chromium
[group('check')]
e2e-web base_href="/high-performance-cpr/": (web base_href)
    flutter test e2e

# Regenerate the German localizations from lib/l10n/app_de.arb
[group('generate')]
l10n:
    flutter gen-l10n

# Web release exactly as on GitHub Pages: self-hosted CanvasKit, offline service worker
[group('build')]
web base_href="/high-performance-cpr/":
    flutter build web --release --no-web-resources-cdn --base-href '{{ base_href }}'
    dart run tool/web/generate_service_worker.dart build/web

# Build the web release and serve it under the Pages base path, like GitHub Pages
[group('build')]
serve-web port="8080": web
    dart run tool/web/serve_web.dart build/web '{{ port }}'

# Debug-signed APK
[group('build')]
apk-debug:
    flutter build apk --debug

# Release APK; signed with android/key.properties if present, else the debug key
[group('build')]
apk-release:
    flutter build apk --release

# Release app bundle for Google Play; same signing rule as apk-release
[group('build')]
aab:
    flutter build appbundle --release
