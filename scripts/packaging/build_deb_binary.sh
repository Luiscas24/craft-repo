#!/usr/bin/env bash
set -euo pipefail

: "${VERSION:?VERSION is required}"
: "${ARCH:?ARCH is required}"
: "${TARGET:?TARGET is required}"
: "${RAW_GH_HOST:?RAW_GH_HOST is required}"
: "${UPSTREAM_REPO:?UPSTREAM_REPO is required}"
: "${BRAND_PATH:?BRAND_PATH is required}"
: "${DOCS_IMG_PATH:?DOCS_IMG_PATH is required}"
: "${HOMEPAGE_HOST:?HOMEPAGE_HOST is required}"
: "${GITHUB_SERVER_URL:?GITHUB_SERVER_URL is required}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES_DIR="${SCRIPT_DIR}/deb-templates"
OUT_DIR="${OUT_DIR:-../out}"
DEB_FILE="${OUT_DIR}/notecraft_${VERSION}_${ARCH}.deb"

mkdir -p "$OUT_DIR"
cargo build --release -p notecraft --target "$TARGET"
cargo deb -p notecraft --no-build --target "$TARGET" -o "$DEB_FILE" \
  --maintainer "Luiscas24 <Luiscas24@https://github.com>"

if ! dpkg-deb -c "$DEB_FILE" | grep -q '\.desktop$'; then
  echo "Injecting .desktop, icons and AppStream metainfo into $DEB_FILE..."
  DEB_TMP="$(mktemp -d)"
  chmod 755 "$DEB_TMP"
  dpkg-deb -R "$DEB_FILE" "$DEB_TMP"

  # 1. Iconos hicolor
  for sz in 32 64 128 256 512; do
    if [ -f "assets/brand/notecraft-${sz}.png" ]; then
      mkdir -p "$DEB_TMP/usr/share/icons/hicolor/${sz}x${sz}/apps"
      cp "assets/brand/notecraft-${sz}.png" "$DEB_TMP/usr/share/icons/hicolor/${sz}x${sz}/apps/notecraft.png"
      cp "assets/brand/notecraft-${sz}.png" "$DEB_TMP/usr/share/icons/hicolor/${sz}x${sz}/apps/io.github.AlienTechSoftware.notecraft.png"
    fi
  done

  # 2. Lanzador .desktop
  mkdir -p "$DEB_TMP/usr/share/applications"
  cp "${TEMPLATES_DIR}/notecraft.desktop" "$DEB_TMP/usr/share/applications/notecraft.desktop"

  # 3. Metadatos AppStream (metainfo.xml)
  mkdir -p "$DEB_TMP/usr/share/metainfo"
  METAINFO_OUT="$DEB_TMP/usr/share/metainfo/io.github.AlienTechSoftware.notecraft.metainfo.xml"
  cp "${TEMPLATES_DIR}/io.github.AlienTechSoftware.notecraft.metainfo.xml.in" "$METAINFO_OUT"
  sed -i "s|__RAW_GH_HOST__|${RAW_GH_HOST}|g" "$METAINFO_OUT"
  sed -i "s|__UPSTREAM_REPO__|${UPSTREAM_REPO}|g" "$METAINFO_OUT"
  sed -i "s|__BRAND_PATH__|${BRAND_PATH}|g" "$METAINFO_OUT"
  sed -i "s|__DOCS_IMG_PATH__|${DOCS_IMG_PATH}|g" "$METAINFO_OUT"
  sed -i "s|__HOMEPAGE_HOST__|${HOMEPAGE_HOST}|g" "$METAINFO_OUT"
  sed -i "s|__GITHUB_SERVER_URL__|${GITHUB_SERVER_URL}|g" "$METAINFO_OUT"

  # 4. Permisos y reempaquetado
  find "$DEB_TMP" -path "$DEB_TMP/DEBIAN" -prune -o -type d -exec chmod 755 {} +
  find "$DEB_TMP/usr" -type f -exec chmod 644 {} +
  chmod 755 "$DEB_TMP/usr/bin/"*

  dpkg-deb --build --root-owner-group "$DEB_TMP" "$DEB_FILE"
  rm -rf "$DEB_TMP"
fi

echo "✅ Paquete binario ${DEB_FILE} generado correctamente."