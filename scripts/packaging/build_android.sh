#!/usr/bin/env bash
set -euo pipefail

: "${ANDROID_KEYSTORE_BASE64:?ANDROID_KEYSTORE_BASE64 is required}"
: "${ANDROID_HOME:?ANDROID_HOME is required}"

APP_NAME="${APP_NAME:-notecraft}"
OUT_DIR="${OUT_DIR:-../out}"
KEYSTORE_TMP="/tmp/release.p12"

trap 'rm -f "$KEYSTORE_TMP"' EXIT
echo "$ANDROID_KEYSTORE_BASE64" | base64 -d > "$KEYSTORE_TMP"

# Evitar que build.sh use variables residuales; firmamos explícitamente al final con apksigner
unset ANDROID_KEYSTORE ANDROID_KEYSTORE_PASSWORD ANDROID_KEY_ALIAS ANDROID_KEY_PASSWORD
bash android/build.sh

APKSIGNER=$(find "$ANDROID_HOME/build-tools" -name "apksigner" | sort -V | tail -n1)
if [ -z "$APKSIGNER" ]; then
  echo "ERROR: No se encontró apksigner en $ANDROID_HOME/build-tools" >&2
  exit 1
fi

RAW_APK=$(find dist/android -name "*.apk" | head -n1)
if [ -z "$RAW_APK" ]; then
  echo "ERROR: No se encontró ningún APK generado en dist/android" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
OUT_APK="${OUT_DIR}/${APP_NAME}-android-arm64.apk"

"$APKSIGNER" sign \
  --ks "$KEYSTORE_TMP" \
  --ks-type PKCS12 \
  --ks-pass pass: \
  --ks-key-alias craftrepo \
  --key-pass pass: \
  --out "$OUT_APK" \
  "$RAW_APK"

"$APKSIGNER" verify --verbose "$OUT_APK"

echo "✅ APK firmado con llave permanente 'craftrepo' y verificado en $OUT_APK."