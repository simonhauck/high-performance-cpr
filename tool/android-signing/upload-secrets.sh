#!/usr/bin/env bash
# Upload the Android release signing key to GitHub Actions secrets.
#
# Usage: tool/android-signing/upload-secrets.sh [key-dir]
#
# Reads release.jks and key.properties from the directory created by
# generate-keystore.sh and stores them as secrets of the github-pages
# environment, which only the release job on main can use. Values are piped
# to gh on stdin, so they never appear in the process list or the terminal.
#
# Environment overrides:
#   GH_ENVIRONMENT  GitHub environment for the secrets (default: github-pages)
set -euo pipefail

key_dir="${1:-${XDG_DATA_HOME:-$HOME/.local/share}/high-performance-cpr/android-signing}"
keystore="$key_dir/release.jks"
properties="$key_dir/key.properties"
environment="${GH_ENVIRONMENT:-github-pages}"

for tool in gh base64; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "$tool not found; run this inside 'nix develop'." >&2
    exit 1
  fi
done

for f in "$keystore" "$properties"; do
  if [ ! -f "$f" ]; then
    echo "Missing $f; run tool/android-signing/generate-keystore.sh first." >&2
    exit 1
  fi
done

property() {
  local value
  value="$(sed -n "s/^$1=//p" "$properties")"
  if [ -z "$value" ]; then
    echo "key.properties has no $1." >&2
    exit 1
  fi
  printf '%s' "$value"
}

set_secret() {
  gh secret set "$1" --env "$environment"
}

base64 -w0 "$keystore" | set_secret ANDROID_KEYSTORE_BASE64
property storePassword | set_secret ANDROID_KEYSTORE_PASSWORD
property keyPassword | set_secret ANDROID_KEY_PASSWORD
property keyAlias | set_secret ANDROID_KEY_ALIAS

echo "Uploaded the Android signing secrets to the '$environment' environment."
