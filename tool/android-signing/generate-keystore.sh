#!/usr/bin/env bash
# Generate the Android release (upload) keystore and a matching key.properties.
#
# Usage: tool/android-signing/generate-keystore.sh [output-dir]
#
# The output directory defaults to a location outside the repository so the
# key cannot be committed by accident. Passwords are generated randomly and
# written only to key.properties; they are never printed. Back up the whole
# output directory in a password manager: a lost key cannot be recovered, and
# a new key means users have to uninstall the app before they can update.
#
# Environment overrides:
#   KEY_ALIAS      alias of the signing key (default: upload)
#   KEY_DNAME      certificate subject (default: CN=High-Performance CPR)
#   KEY_VALIDITY   validity in days (default: 10000, about 27 years)
set -euo pipefail

out_dir="${1:-${XDG_DATA_HOME:-$HOME/.local/share}/high-performance-cpr/android-signing}"
keystore="$out_dir/release.jks"
properties="$out_dir/key.properties"
alias="${KEY_ALIAS:-upload}"
dname="${KEY_DNAME:-CN=High-Performance CPR}"
validity="${KEY_VALIDITY:-10000}"

for tool in keytool base64; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "$tool not found; run this inside 'nix develop'." >&2
    exit 1
  fi
done

if [ -e "$keystore" ] || [ -e "$properties" ]; then
  echo "Refusing to overwrite an existing key in $out_dir." >&2
  echo "Move it away first if you really want a new key." >&2
  exit 1
fi

umask 077
mkdir -p "$out_dir"

# PKCS12 keystores use one password for the store and the key.
random="$(head -c 48 /dev/urandom | base64 -w0)"
random="${random//[\/+=]/}"
password="${random:0:40}"
unset random
export KEYSTORE_PASSWORD="$password"

keytool -genkeypair \
  -keystore "$keystore" \
  -storetype PKCS12 \
  -storepass:env KEYSTORE_PASSWORD \
  -keypass:env KEYSTORE_PASSWORD \
  -alias "$alias" \
  -keyalg RSA \
  -keysize 4096 \
  -validity "$validity" \
  -dname "$dname" \
  >/dev/null

cat >"$properties" <<EOF
storePassword=$password
keyPassword=$password
keyAlias=$alias
EOF
unset password KEYSTORE_PASSWORD

chmod 600 "$keystore" "$properties"

echo "Created:"
echo "  $keystore"
echo "  $properties"
echo
echo "Certificate SHA-256 fingerprint:"
keytool -list -keystore "$keystore" -storetype PKCS12 \
  -storepass:file <(sed -n 's/^storePassword=//p' "$properties") \
  -alias "$alias" |
  sed -n 's/^.*(SHA-256): /  /p'
echo
echo "Next steps:"
echo "  1. Back up both files in your password manager."
echo "  2. Upload the secrets: tool/android-signing/upload-secrets.sh \"$out_dir\""
echo "  3. Optional, for signed local builds: ln -s \"$properties\" android/key.properties"
