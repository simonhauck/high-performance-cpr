#!/usr/bin/env bash
# Generates the public legal pages (Datenschutz, Impressum) in web/ from the Markdown sources in
# assets/legal/. Needs Nix; pandoc is fetched ad hoc.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

build() {
  local source="$1" target="$2" title="$3"
  nix shell nixpkgs#pandoc --command pandoc \
    --from markdown --to html5 --standalone \
    --template "$root/tool/legal/template.html" \
    --metadata lang=de \
    --metadata "pagetitle=$title" \
    --output "$root/web/$target" \
    "$root/assets/legal/$source"
}

build datenschutz.md datenschutz.html "Datenschutzerklärung – HP-CPR"
build impressum.md impressum.html "Impressum – HP-CPR"
