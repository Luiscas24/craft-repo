#!/usr/bin/env bash
set -euo pipefail

: "${VERSION:?VERSION is required}"
: "${DEB_FILE:?DEB_FILE is required}"
: "${ARCH:?ARCH is required}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
POST_SCRIPT="${SCRIPT_DIR}/rpm-templates/post.sh"

APP_NAME="${APP_NAME:-notecraft}"
APP_DESC="${APP_DESC:-Clean-room OneNote alternative built in Rust}"
APP_LICENSE="${APP_LICENSE:-MIT OR Apache-2.0}"
GH_HOST="${GH_HOST:-github.com}"
UPSTREAM_REPO="${UPSTREAM_REPO:-AlienTechSoftware/notecraft}"
OUT_DIR="${OUT_DIR:-../out}"

RPM_ARCH="$ARCH"
[ "$RPM_ARCH" = "amd64" ] && RPM_ARCH="x86_64"
[ "$RPM_ARCH" = "arm64" ] && RPM_ARCH="aarch64"

if [ ! -f "$DEB_FILE" ]; then
  echo "ERROR: No se encontró el paquete base $DEB_FILE" >&2
  exit 1
fi

RPM_ROOT="$(mktemp -d)"
trap 'rm -rf "$RPM_ROOT"' EXIT

dpkg-deb -x "$DEB_FILE" "$RPM_ROOT"
mkdir -p "$OUT_DIR"

OUT_RPM="${OUT_DIR}/${APP_NAME}-${VERSION}-1.${RPM_ARCH}.rpm"

fpm -s dir -t rpm \
  -n "$APP_NAME" \
  -v "$VERSION" \
  --iteration 1 \
  -a "$RPM_ARCH" \
  --maintainer "Luiscas24 <Luiscas24@${GH_HOST}>" \
  --description "$APP_DESC" \
  --url "https://${GH_HOST}/${UPSTREAM_REPO}" \
  --license "$APP_LICENSE" \
  --rpm-autoreq \
  --after-install "$POST_SCRIPT" \
  --after-remove "$POST_SCRIPT" \
  -C "$RPM_ROOT" \
  -p "$OUT_RPM" \
  .

echo "✅ Paquete RPM generado correctamente en $OUT_RPM."
