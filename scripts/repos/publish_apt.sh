#!/usr/bin/env bash
set -euo pipefail

APT_DIR="${APT_DIR:-apt}"

if [ ! -d "$APT_DIR/pool" ]; then
  echo "ERROR: No se encontró el directorio $APT_DIR/pool" >&2
  exit 1
fi

cd "$APT_DIR"

dpkg-scanpackages --multiversion pool/ > Packages
gzip -kf Packages
apt-ftparchive release . > Release
gpg --batch --yes -abs -o Release.gpg Release
gpg --batch --yes --clearsign -o InRelease Release

echo "✅ Metadatos y firmas GPG del repositorio APT generados correctamente."
