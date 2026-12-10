#!/usr/bin/env bash
# Generates the service worker of the web app after `flutter build web`.
#
# Lists every file of the web build as the precache list and derives the cache
# version from their content, then writes build/web/service_worker.js from
# tool/web/service_worker.js. Fails if a core file is missing.
#
# Usage: tool/web/generate_service_worker.sh [build/web]
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
build_dir="${1:-$root/build/web}"
template="$root/tool/web/service_worker.js"
worker="service_worker.js"

if [[ ! -f "$build_dir/index.html" ]]; then
  echo "generate_service_worker: no web build in $build_dir; run 'flutter build web' first." >&2
  exit 1
fi

cd "$build_dir"

# Everything the app may load, except the workers themselves, build metadata,
# and debug symbols. The skwasm and wimp renderers only load in a --wasm
# build. LC_ALL=C keeps the order, and with it the version, stable.
skip_wasm_renderers=()
if ! grep -q '"renderer":"skwasm"' flutter_bootstrap.js; then
  skip_wasm_renderers=(! -path './canvaskit/skwasm*' ! -path './canvaskit/wimp*')
fi
files="$(
  find . -type f \
    ! -path "./$worker" \
    ! -path './flutter_service_worker.js' \
    ! -path './.last_build_id' \
    ! -name '*.map' \
    ! -name '*.symbols' \
    "${skip_wasm_renderers[@]}" \
    | sed 's|^\./||' | LC_ALL=C sort
)"

# Core files the app cannot start without.
core=(
  index.html
  main.dart.js
  flutter_bootstrap.js
  manifest.json
  canvaskit/canvaskit.js
  canvaskit/canvaskit.wasm
  canvaskit/chromium/canvaskit.js
  canvaskit/chromium/canvaskit.wasm
  assets/FontManifest.json
  assets/assets/fonts/Roboto-Regular.ttf
)
for file in "${core[@]}"; do
  if ! grep -qxF "$file" <<<"$files"; then
    echo "generate_service_worker: core file $file is missing from $build_dir." >&2
    exit 1
  fi
done

version="$(
  while IFS= read -r file; do sha256sum "$file"; done <<<"$files" \
    | sha256sum | cut -c1-16
)"
precache="$(jq --raw-input --slurp --compact-output 'split("\n") | map(select(length > 0))' <<<"$files")"

# In bash 5.2, & in a replacement would insert the match; keep it literal.
shopt -u patsub_replacement 2>/dev/null || true
content="$(<"$template")"
content="${content//__HP_CACHE_VERSION__/$version}"
content="${content//__HP_PRECACHE__/$precache}"
printf '%s\n' "$content" >"$worker"

echo "Generated $build_dir/$worker: cache hp-cpr-$version, $(wc -l <<<"$files") files."
