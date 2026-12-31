#!/usr/bin/env bash
set -euo pipefail

: "${VERSION:?VERSION is required}"
: "${REPO_URL:?REPO_URL is required}"
: "${GL_PROJ_ID:?GL_PROJ_ID is required}"
: "${ANDROID_KEYSTORE_BASE64:?ANDROID_KEYSTORE_BASE64 is required}"
: "${GITLAB_TOKEN:?GITLAB_TOKEN is required}"
: "${RAW_GH_HOST:?RAW_GH_HOST is required}"
: "${UPSTREAM_REPO:?UPSTREAM_REPO is required}"
: "${BRAND_PATH:?BRAND_PATH is required}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_NAME="${APP_NAME:-notecraft}"
GL_REPO_PATH="${GL_REPO_PATH:-Luiscas24/craft-repo}"
FDROID_DIR="${FDROID_DIR:-fdroid}"

# 1. Preparar directorio, keystore PKCS12 y configuración de F-Droid
mkdir -p "${FDROID_DIR}/repo/icons"
echo "$ANDROID_KEYSTORE_BASE64" | base64 -d > "${FDROID_DIR}/keystore.p12"
trap 'rm -f "${FDROID_DIR}/keystore.p12"' EXIT

cat > "${FDROID_DIR}/config.yml" <<EOF
repo_url: "${REPO_URL}/fdroid/repo"
repo_name: "CraftRepo F-Droid"
repo_description: "Signed Craft apps repository"
keystore: keystore.p12
repo_keyalias: craftrepo
keystorepass: ""
keypass: ""
EOF

# 2. Subir APK a GitLab Generic Packages (entrega directa 200 OK sin redirecciones 302)
GITLAB_HOST=gitlab.com glab packages upload "${FDROID_DIR}/repo/${APP_NAME}-android-arm64.apk" \
  --name "${APP_NAME}" \
  --version "${VERSION}" \
  --repo "${GL_REPO_PATH}"

# 3. Descargar icono del repositorio y generar metadatos base de F-Droid
curl -fsSL "${RAW_GH_HOST}/${UPSTREAM_REPO}/${BRAND_PATH}/${APP_NAME}-512.png" -o "${FDROID_DIR}/repo/icons/icon.png"

(
  cd "${FDROID_DIR}"
  fdroid update --create-metadata
)

# 4. Inyectar mirrors en index-v1.jar e index-v2.json, recalcular entry.jar y firmar con jarsigner
VERSION="$VERSION" GL_PROJ_ID="$GL_PROJ_ID" APP_NAME="$APP_NAME" FDROID_DIR="$FDROID_DIR" \
  python3 "${SCRIPT_DIR}/patch_fdroid_index.py"

echo "✅ Índice y firmas PKCS12 del repositorio F-Droid generados correctamente."
