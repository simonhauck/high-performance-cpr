# Delivery

How changes get from a pull request to the published app. The reasoning behind the release-gated site is recorded in [ADR 0002](adr/0002-release-gated-github-pages.md).

The public web app is available at <https://simonhauck.github.io/high-performance-cpr/>. It serves the latest GitHub Release, not `main`.

## Pull requests

Every pull request runs the same checks in CI. CI calls the recipes from the `justfile` (`just --list` describes each), so they run locally the same way:

- `just format-check analyze l10n`, plus a diff check that the generated files in `lib/l10n` are up to date
- `just test` and `just test-web`, in shards
- `just test-tool`: unit tests of the build tools, such as the service worker generator
- `just e2e-web`: the release web build exactly as for GitHub Pages (see [Offline web app](development.md#offline-web-app)), then the end-to-end test of the offline web app in headless Chromium on it (see [`testing.md`](testing.md#end-to-end-test-of-the-web-app)); CI passes the base path derived from the repository name
- `just apk-release` and `just aab`, debug-signed
- `actionlint` and `nixfmt --check flake.nix`
- Conventional PR title and exactly one type label

The tests run in parallel shards (two on the VM, three on Chrome); the `Tests passed` job gates them. See [`testing.md`](testing.md).

The type label follows the PR title:

| Title type | Label |
| --- | --- |
| `fix` | `bug` |
| `feat` | `feature` |
| `docs` | `documentation` |
| everything else | `maintenance` |

release-please PRs are exempt from the label check.

## Direct pushes and dependency updates

Direct pushes to `main` are allowed, but they are not checked before they land. Force pushes and deletions are blocked. The local pre-push hook (see [`development.md`](development.md#dev-shell)) catches most problems early.

Renovate merges minor, patch, pin, and digest updates directly into `main` once CI passes on its `renovate/**` branch. Major updates and failed automerges arrive as PRs labeled `dependencies` and `maintenance`.

## Releases

release-please keeps one release PR open. Merge it when you want to cut a release. Merging it bumps `pubspec.yaml` (including the `+build` number) and `CHANGELOG.md`; the CI/CD workflow then checks the merged commit, creates the `vX.Y.Z` tag and GitHub Release, deploys the release build to Pages, and attaches:

- `high-performance-cpr-<version>.apk`: release-mode, signed with the release key (see [Android signing](#android-signing)), for direct installs
- `high-performance-cpr-<version>.aab`: Android App Bundle signed with the same key, for manual upload to Google Play internal testing
- `high-performance-cpr-web-<version>.zip`

Installed web apps pick up a new release in the background: the browser finds the new service worker within about ten minutes (GitHub Pages caches for 600 s), downloads the whole build, and the app offers "Jetzt neu starten" on the start page. Users who never tap it get the new version at the next start after all app windows were closed.

The release PR itself does not run CI because release-please uses `GITHUB_TOKEN`. The merged release commit is checked before anything is tagged or deployed.

Google Play uploads are manual: download the `.aab` from the GitHub Release and upload it to the internal testing track in the Play Console. Play rejects a `versionCode` it has already seen; release-please bumps the `+build` number in `pubspec.yaml` with every release, so each release bundle can be uploaded once. Automated Play publishing is out of scope for now.

## Android signing

Release APKs and app bundles are signed with one long-lived key, our **upload key**. Google Play uses [Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756) with two keys:

| Key | Held by | Signs |
| --- | --- | --- |
| Upload key (`release.jks`) | us: password manager and `github-pages` secrets | the GitHub Release APK and the AAB we upload; Play checks it and removes it |
| App signing key | Google only, generated in Play Console | the APKs Play installs on devices |

What a lost or leaked upload key means differs per channel:

- **Google Play:** request an upload key reset in Play Console. Play installs keep updating, because their signature comes from Google's app signing key.
- **GitHub Release APK:** there is no recovery. A new key forces everyone who installed the GitHub APK to uninstall before they can update.

Because the two channels are signed with different keys, a device cannot switch between the GitHub APK and the Play app without uninstalling first, which deletes the app's local data. Treat the GitHub APK as a test artifact and the Play app as the channel for users.

Only the release job signs. Its secrets live in the `github-pages` environment, which only `main` can deploy from, so PR and `main` check runs cannot read them; their APK artifacts stay debug-signed. Switching between a debug-signed and a release-signed APK on a device requires uninstalling first.

The upload key (`release.jks` and `key.properties`) is backed up in the password manager and kept locally in `~/.local/share/high-performance-cpr/android-signing/`. It is stored as the secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, and `ANDROID_KEY_ALIAS` on the `github-pages` environment. `key.properties` may name the keystore with an optional `storeFile`; without it, Gradle uses `release.jks` next to `key.properties`.

The release job passes the secrets explicitly to the `build-apk` and `build-aab` actions with `signing: release`. Each action writes `android/key.properties`, builds with `just apk-release` or `just aab`, and runs `tool/android-signing/verify-signature.sh`, which fails unless the artifact's certificate SHA-256 matches the keystore's. An empty secret fails the build instead of falling back to the debug key. Without inputs, the actions build debug-signed, as the PR and `main` checks do. To check a local build: `tool/android-signing/verify-signature.sh build/app/outputs/bundle/release/app-release.aab`. Gradle uses `android/key.properties` when it exists and falls back to the debug key otherwise. For a signed local build, link the file:

```bash
ln -s ~/.local/share/high-performance-cpr/android-signing/key.properties android/key.properties
```

## CI caches

The `setup` action restores the Nix store, pub, and Gradle caches. The Nix store cache key contains the job's prefix (`nix-ci`, `nix-android`), the OS, the installed Nix version, and the hash of `flake.lock`. With the version in the key, a Nix update starts with fresh caches.

`determinate-nix-action` is pinned to 3.24.5: Determinate Nix 3.25.0 adds a `provenance` column to the store database, and `cache-nix-action` fails to merge that database on every cache restore ([cache-nix-action#372](https://github.com/nix-community/cache-nix-action/issues/372)). Remove the pin in `.github/actions/setup/action.yml` once that issue is fixed.

If a restored cache still breaks the setup, run the **Delete caches** workflow from the Actions tab (`gh workflow run delete-caches.yml -f key-prefix=nix-`). It deletes every cache whose key starts with the given prefix; the next run of each job builds without it and saves a new one.

## Rollback

Revert the bad commit on `main` and merge a new release PR. The live page stays on the previous release until the new release is published. For the APK, use the previous GitHub Release asset. Play Store rollback will be documented with the Play workflow.

Installed web apps keep running the bad release from their cache after the fix is published. Each one picks up the fix through the normal update flow: at its next start with internet, the browser finds the new service worker, downloads the whole build, and the app offers "Jetzt neu starten" on the start page; without the tap, the fix takes over at the next start after all app windows were closed. Devices that stay offline keep the bad release until they are online again.

The browser checks `service_worker.js` for updates on its own, independent of the app code, so this also works when the bad release breaks the Dart side. Keep the worker's file name and path stable: a renamed worker is never found by clients that still have the old one registered.

If the worker itself is broken (for example it never installs a new version), release a worker that deletes the `hp-cpr-*` caches and unregisters itself. Clients fetch it at their next online start and load the app from the network again; restore the normal worker with the following release.
