#!/usr/bin/env bash
set -euo pipefail

: "${ARCH:?ARCH is required}"
: "${TARGET:?TARGET is required}"

OUT_DIR="${OUT_DIR:-../out}"
VERSION=$(grep -m1 '^version =' Cargo.toml | cut -d'"' -f2)

if [ -z "$VERSION" ]; then
  echo "❌ Error: No se pudo extraer VERSION desde Cargo.toml" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
cargo zigbuild --release -p notecraft --target "$TARGET"

TAR_FILE="${OUT_DIR}/notecraft-${VERSION}-macos-${ARCH}.tar.gz"
tar -czf "$TAR_FILE" -C "target/${TARGET}/release" notecraft

echo "✅ Paquete macOS ${TAR_FILE} generado correctamente."
