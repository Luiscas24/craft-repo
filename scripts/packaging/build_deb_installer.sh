#!/usr/bin/env bash
set -euo pipefail

: "${VERSION:?VERSION is required}"
: "${REL_BASE:?REL_BASE is required}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATES_DIR="${SCRIPT_DIR}/deb-templates"
UPLOAD_DIR="${UPLOAD_DIR:-upload_bin}"
OUT_DIR="${OUT_DIR:-apt/pool/main}"
PKG_DIR="installer-pkg"

DEB_REF=$(find "$UPLOAD_DIR" -name "*amd64.deb" | head -n1)
REAL_DEPENDS=$(dpkg-deb -f "$DEB_REF" Depends || true)

rm -rf "$PKG_DIR"
mkdir -p "$PKG_DIR/DEBIAN" "$PKG_DIR/usr/bin" "$OUT_DIR"

SHA256_AMD64=$(sha256sum "${UPLOAD_DIR}/notecraft_${VERSION}_amd64.deb" | awk '{print $1}')
SHA256_ARM64=$(sha256sum "${UPLOAD_DIR}/notecraft_${VERSION}_arm64.deb" | awk '{print $1}')

cp "${TEMPLATES_DIR}/installer.sh" "$PKG_DIR/usr/bin/notecraft-installer"
sed -i "s|__VERSION__|${VERSION}|g" "$PKG_DIR/usr/bin/notecraft-installer"
sed -i "s|__REL_BASE__|${REL_BASE}|g" "$PKG_DIR/usr/bin/notecraft-installer"
sed -i "s|__SHA256_AMD64__|${SHA256_AMD64}|g" "$PKG_DIR/usr/bin/notecraft-installer"
sed -i "s|__SHA256_ARM64__|${SHA256_ARM64}|g" "$PKG_DIR/usr/bin/notecraft-installer"
chmod 755 "$PKG_DIR/usr/bin/notecraft-installer"

for hook in preinst postinst prerm postrm; do
  cp "${TEMPLATES_DIR}/${hook}" "$PKG_DIR/DEBIAN/${hook}"
  chmod 755 "$PKG_DIR/DEBIAN/${hook}"
done

if [ -n "$REAL_DEPENDS" ]; then
  DEP_LINE="curl, ca-certificates, ${REAL_DEPENDS}"
else
  DEP_LINE="curl, ca-certificates"
fi

printf '%s\n' \
  'Package: notecraft' \
  "Version: ${VERSION}" \
  'Architecture: all' \
  'Maintainer: Luiscas24 <Luiscas24@https://github.com>' \
  "Depends: ${DEP_LINE}" \
  'Description: NoteCraft installer' \
  ' Downloads and configures NoteCraft from GitHub Releases.' \
  > "$PKG_DIR/DEBIAN/control"

dpkg-deb --build --root-owner-group "$PKG_DIR" "${OUT_DIR}/notecraft_${VERSION}_all.deb"
rm -rf "$PKG_DIR"

echo "✅ Paquete instalador ${OUT_DIR}/notecraft_${VERSION}_all.deb generado correctamente."
