#!/bin/sh
set -e

VERSION="__VERSION__"
REL_BASE="__REL_BASE__"
SHA256_AMD64="__SHA256_AMD64__"
SHA256_ARM64="__SHA256_ARM64__"
ARCH="$(dpkg --print-architecture)"

case "$ARCH" in
  amd64) EXPECTED_SHA256="$SHA256_AMD64" ;;
  arm64) EXPECTED_SHA256="$SHA256_ARM64" ;;
  *) echo "ERROR: Unsupported architecture: $ARCH"; exit 1 ;;
esac

URL="${REL_BASE}/notecraft_${VERSION}_${ARCH}.deb"
STATE_DIR="/var/lib/notecraft-installer"
BACKUP_DIR="${STATE_DIR}/backup"
OLD_LIST="${STATE_DIR}/files.list"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading NoteCraft ${VERSION} for ${ARCH}..."
if curl -fL --retry 3 --progress-bar -o "$TMP/notecraft.deb" "$URL"; then
  echo "Download successful. Verifying SHA256 checksum..."
  ACTUAL_SHA256="$(sha256sum "$TMP/notecraft.deb" | awk '{print $1}')"
  if [ "$ACTUAL_SHA256" != "$EXPECTED_SHA256" ]; then
    echo "ERROR: SHA256 checksum mismatch!"
    echo "Expected: $EXPECTED_SHA256"
    echo "Actual:   $ACTUAL_SHA256"
    if [ -d "$BACKUP_DIR" ]; then
      echo "Restoring previous installation from backup..."
      cp -a "$BACKUP_DIR"/. /
      rm -rf "$BACKUP_DIR"
    fi
    exit 1
  fi
  echo "Checksum verified."
else
  echo "ERROR: Download failed."
  if [ -d "$BACKUP_DIR" ]; then
    echo "Restoring previous installation from backup..."
    cp -a "$BACKUP_DIR"/. /
    rm -rf "$BACKUP_DIR"
    echo "Previous installation restored."
  else
    echo "No backup available. Installation failed."
  fi
  exit 1
fi

mkdir -p "$TMP/root"
chmod 755 "$TMP" "$TMP/root"
dpkg-deb -x "$TMP/notecraft.deb" "$TMP/root"
find "$TMP/root" -type d -exec chmod 755 {} +

if [ -f "$OLD_LIST" ]; then
  echo "Removing previous installed files..."
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    if [ -f "/$f" ] || [ -L "/$f" ]; then
      rm -f "/$f"
    fi
  done < "$OLD_LIST"
fi

echo "Installing NoteCraft files..."
tar -C "$TMP/root" -cf - . | tar -C / --no-overwrite-dir -xf -
mkdir -p "$STATE_DIR"
dpkg-deb -c "$TMP/notecraft.deb" | awk '{print $NF}' | sed 's|^\./||' | grep -v '/$' > "$OLD_LIST"
rm -rf "$BACKUP_DIR"
ldconfig || true
update-desktop-database -q || true
gtk-update-icon-cache /usr/share/icons/hicolor || true
echo "NoteCraft installed successfully."