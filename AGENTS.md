# AGENTS.md

## Project

Flutter companion app for the High-Performance CPR standard. The app supports the resuscitation workflow with timing and sequence information.

## Commands

Every build and check is a recipe in the `justfile` at the repo root; `just --list` is the reference. CI (composite actions in `.github/actions/`, `.github/workflows/checks.yml`) and the pre-push hook call the same recipes. Add or change a command in the `justfile`, not in CI or the docs. Keep recipes plain command lists; logic belongs in Dart under `tool/`.

Human-facing setup and delivery docs live in `docs/development.md` (dev shell, running, builds, project structure, MCP) and `docs/delivery.md` (CI checks, releases, rollback). Keep them in sync when recipes or workflows change.

If the environment is not already active via `nix develop` or direnv:

```bash
nix develop --command just <recipe>
```

Quality checks before wrapping up:

```bash
just check      # format check, analyze, VM tests, tool tests
just test-web   # tests on Chrome
just e2e-web    # when the web build or the offline behaviour changed
```

`just test` and `just test-web` pass extra arguments to `flutter test`: `just test test/app_test.dart`, `just test --name "starts a case"`.

## Issues

- Link every sub-issue to its parent spec in GitHub: `gh issue create --parent <parent> ...`, or `gh issue edit <parent> --add-sub-issue <child>` for an existing issue. Use a `Part of #<parent>` line only when native sub-issues are unavailable.
- Express dependencies with GitHub's native blocked-by relation: `gh issue edit <child> --add-blocked-by <blocker>`, or `gh issue create --blocked-by <blocker> ...`. Do not record a dependency only as prose.
- Remove stale relations with `--remove-sub-issue` / `--remove-blocked-by`.

## Commits

All commits follow [Conventional Commits](https://www.conventionalcommits.org/):

```text
<type>(<optional scope>): <description>

[optional body]

[optional footer(s)]
```

- Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
- Use the imperative mood, lowercase, and no trailing period: `feat(timer): add cycle countdown`.
- Keep the subject at 72 characters or fewer.
- Mark breaking changes with `!` after the type/scope and explain them in a `BREAKING CHANGE:` footer.
- Commit messages and PR descriptions are English; user-facing UI strings stay German (see below).

## Pull requests

- PR titles use the same Conventional Commits format, since a squash merge turns the title into the commit message.
- Apply exactly one PR type label: `bug`, `feature`, `documentation`, or `maintenance`. Derive it from the title: `fix` → `bug`, `feat` → `feature`, `docs` → `documentation`, everything else → `maintenance`. release-please PRs (`autorelease: pending`) are exempt.
- In the PR body, link every issue the PR fully resolves with its own closing keyword: `Closes #12`, `Fixes #34`, `Resolves #56`. GitHub closes these issues automatically when the PR merges into the default branch.
- Use `Part of #12` when the PR only contributes to an issue; this does not auto-close it.
- In addition to the `/pr` skill template, end the body with a `## Related issues` section containing those links.

## Delivery

- The public web app is the latest GitHub Release at <https://simonhauck.github.io/high-performance-cpr/>. `main` is a checked development state, not the published site.
- CI runs on pull requests and on `main`. Direct pushes to `main` are allowed; force pushes and deletions are blocked. Releases and Pages deployments are gated by the CI checks.
- Releases are batched by release-please. Merge the release PR manually; do not auto-merge it. `GITHUB_TOKEN` is used deliberately, so the generated release PR does not run CI; the merged release commit is checked before tagging or deploying.
- Renovate merges minor, patch, pin, and digest updates directly into `main` without a PR (`automergeType: branch`) once CI passes on its `renovate/**` branch; it may bypass the PR ruleset for this. Major updates and failed automerges arrive as PRs labeled `dependencies` and `maintenance`.
- The APK and AAB attached to a release are signed with the release (upload) key from the `github-pages` environment secrets; see `tool/android-signing/`. APKs built by PR and `main` checks stay debug-signed. Never read, print, or commit the keystore or `key.properties`.
- The AAB is uploaded to Google Play internal testing by hand. Automated Play publishing is out of scope for now.
- `nix develop` points the local git hooks at `.githooks`; the pre-push hook runs `just check` (format, analyze, VM tests, and tool tests). Bypass it only deliberately with `git push --no-verify`.

## UI language

- The entire visible interface is German.
- No hardcoded UI text: add new strings to `lib/l10n/app_de.arb` and run `just l10n`.
- The generated `app_localizations*.dart` files are versioned.
- The app is currently pinned to `Locale('de')` in `lib/app.dart`.

## Code language

- Domain nouns from `GLOSSARY.md` keep their German term in code identifiers: `Reanimationsfall`, `Startzeit`, `Druckphase`, `Leitlinienprofil`.
- Technical scaffolding and framework concepts stay English: `Clock`, `Settings`, `Page`, `Snapshot`, `Chip`, `Timer`.
- Methods and tests use English verbs with the German domain nouns: `startReanimationsfall`, `enterAnalysephase`.
- L10n keys stay English identifiers; their values are German.
- See `docs/adr/0001-german-domain-terms-in-code.md`.

## Platforms

- Android and web are the active targets.
- iOS will only be added once macOS/Xcode is available. Do not create iOS platform files on Linux.
- The Nix dev shell includes Android SDK 36, Build-Tools 36.0.0, and NDK 28.2. After a Flutter upgrade, check the versions in `flake.nix` and run `flutter doctor -v`.

## Architecture

- Feature-first structure under `lib/features/<feature>/presentation/`.
- Cross-feature UI infrastructure lives under `lib/ui/`; feature-specific UI stays under `lib/features/<feature>/presentation/`.
- Do not invent CPR domain logic; the concrete HP-CPR workflow is still being agreed on.
- Implement new features only after the domain requirements have been agreed.

## Layout

- All spacing, corner radii, icon sizes, touch targets, and compact/regular geometry decisions live in `lib/ui/layout/page_layout.dart`.
- Do not add inline pixel offsets or compact/regular geometry ternaries in feature widgets. Use the `PageLayout` static tokens and semantic getters. Text styles may still branch on `layout.isCompact`.
- Shared timer-page frames belong in `PageScaffold`; settings and dialogs keep their own shells but still use the same spacing tokens.
- Add new shared geometry values to `PageLayout` and reuse them instead of defining local copies in widgets.

## Tests

- Test files mirror `lib/`: `lib/features/x/domain/y.dart` has its tests in `test/features/x/domain/y_test.dart`; `lib/ui/` and `lib/core/` mirror to `test/ui/` and `test/core/`.
- Test a rule at the lowest layer that can observe it: a domain test first, then a widget test that pumps a single page or dialog with fakes. Only a few full-app flows live in `test/app_test.dart`.
- Tests of the build tools in `tool/` live in `tool/test/`, mirroring `tool/`, and run with `just test-tool`. The end-to-end test of the web build lives in `e2e/`.
- Shared helpers and fakes live in `test/support/`. Do not copy `pumpApp` and similar helpers into individual files.
- Tests must not depend on order or shard: no state shared between tests, and every test sets up what it needs.
- CI splits the tests into shards. Run one locally with `just test --total-shards N --shard-index i` (`just test-web ...` for the web shards).
- See [`docs/testing.md`](docs/testing.md) for layout, layers, fakes, naming, and sharding.

## MCP

The Dart/Flutter MCP server is configured in `opencode.json` (OpenCode) and `.mcp.json` (Claude Code); keep both in sync. It is started directly via `dart mcp-server`, so OpenCode and Claude Code must run from the Nix dev shell so that `dart` is on the `PATH`. If a shared OpenCode background service is already running outside the dev shell, use `opencode --standalone` or stop the service before starting and restart it inside the dev shell. After code changes to a running app, use hot reload or hot restart.

## Agent skills

### Issue tracker

Issues and specs live as GitHub issues in this repo, managed via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Five canonical triage roles with their default names (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and one `docs/adr/` at the repo root. See `docs/agents/domain.md`.
