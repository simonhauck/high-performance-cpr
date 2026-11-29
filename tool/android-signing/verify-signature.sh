#!/usr/bin/env bash
# Verify that an APK or AAB is signed with the key from android/key.properties.
#
# Usage: tool/android-signing/verify-signature.sh <app.apk|app.aab> [key.properties]
#
# Compares the SHA-256 fingerprint of the artifact's signing certificate with
# the certificate in the keystore. Prints only fingerprints, never passwords.
set -euo pipefail

artifact="${1:?usage: verify-signature.sh <app.apk|app.aab> [key.properties]}"
properties="${2:-android/key.properties}"

if [ ! -f "$artifact" ]; then
  echo "Missing $artifact." >&2
  exit 1
fi
if [ ! -f "$properties" ]; then
  echo "Missing $properties; nothing to compare the signature with." >&2
  exit 1
fi

property() {
  sed -n "s/^$1=//p" "$properties"
}

normalize() {
  tr -d ': ' | tr '[:upper:]' '[:lower:]'
}

store_file="$(property storeFile)"
if [ -z "$store_file" ]; then
  store_file="$(dirname "$(readlink -f "$properties")")/release.jks"
fi

expected="$(
  keytool -list -keystore "$store_file" -storetype PKCS12 \
    -storepass:file <(property storePassword) \
    -alias "$(property keyAlias)" |
    sed -n 's/^.*(SHA-256): //p' | normalize
)"

case "$artifact" in
  *.apk)
    apksigner="$(printf '%s\n' "$ANDROID_HOME"/build-tools/*/apksigner | sort -V | tail -n 1)"
    actual="$(
      "$apksigner" verify --print-certs "$artifact" |
        sed -n 's/^Signer #[0-9]* certificate SHA-256 digest: //p' | normalize
    )"
    ;;
  *.aab)
    actual="$(
      keytool -printcert -jarfile "$artifact" |
        sed -n 's/^[[:space:]]*SHA256: //p' | normalize
    )"
    ;;
  *)
    echo "Unsupported artifact $artifact; expected .apk or .aab." >&2
    exit 1
    ;;
esac

echo "Expected certificate SHA-256: $expected"
echo "Artifact certificate SHA-256: ${actual:-none}"

if [ -z "$expected" ] || [ "$actual" != "$expected" ]; then
  echo "$artifact is not signed (only) with the release key." >&2
  exit 1
fi
