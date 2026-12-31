#!/usr/bin/env bash
set -euo pipefail

: "${VERSION:?VERSION is required}"
: "${GL_RPM_BASE:?GL_RPM_BASE is required}"
: "${GITLAB_TOKEN:?GITLAB_TOKEN is required}"

APP_NAME="${APP_NAME:-notecraft}"
APP_ID="${APP_ID:-io.github.AlienTechSoftware.notecraft}"
GL_REPO_PATH="${GL_REPO_PATH:-Luiscas24/craft-repo}"
RPM_DIR="${RPM_DIR:-rpm}"

# 1. Subir RPMs ya firmados a GitLab Generic Packages (entrega directa 200 OK sin redirecciones 302)
for f in "${RPM_DIR}"/*.rpm; do
  GITLAB_HOST=gitlab.com glab packages upload "$f" \
    --name "${APP_NAME}-rpm" \
    --version "${VERSION}" \
    --repo "${GL_REPO_PATH}"
done

# 2. Generar metadatos DNF/YUM apuntando a GitLab
createrepo_c --baseurl "${GL_RPM_BASE}" "${RPM_DIR}/"

# 3. Extraer un RPM a un directorio temporal para que appstreamcli compose lea usr/share/
mkdir -p "${RPM_DIR}/compose-root"
(cd "${RPM_DIR}/compose-root" && rpm2cpio "../${APP_NAME}-${VERSION}-1.x86_64.rpm" | cpio -idmu --quiet)

appstreamcli compose \
  --origin=craft-repo \
  --result-root="${RPM_DIR}/appstream-out" \
  --data-dir="${RPM_DIR}/appstream-out/xml" \
  --icons-dir="${RPM_DIR}/appstream-out/icons" \
  "${RPM_DIR}/compose-root"

if [ -f "${RPM_DIR}/appstream-out/xml/craft-repo.xml.gz" ]; then
  APP_NAME="$APP_NAME" APP_ID="$APP_ID" RPM_DIR="$RPM_DIR" python3 - <<'EOF'
import gzip
import os

app_name = os.environ["APP_NAME"]
app_id = os.environ["APP_ID"]
xml_path = f'{os.environ["RPM_DIR"]}/appstream-out/xml/craft-repo.xml.gz'

with gzip.open(xml_path, "rt", encoding="utf-8") as f:
    xml = f.read()

if "<pkgname>" not in xml:
    xml = xml.replace(
        f"<id>{app_id}</id>",
        f"<id>{app_id}</id>\n    <pkgname>{app_name}</pkgname>"
    )

with gzip.open(xml_path, "wt", encoding="utf-8") as f:
    f.write(xml)
EOF
  modifyrepo_c --mdtype=appstream "${RPM_DIR}/appstream-out/xml/craft-repo.xml.gz" "${RPM_DIR}/repodata/"
fi

if [ -d "${RPM_DIR}/appstream-out/icons" ] && [ -n "$(ls -A "${RPM_DIR}/appstream-out/icons")" ]; then
  tar -czf "${RPM_DIR}/appstream-out/craft-repo-icons.tar.gz" -C "${RPM_DIR}/appstream-out/icons" .
  modifyrepo_c --mdtype=appstream-icons "${RPM_DIR}/appstream-out/craft-repo-icons.tar.gz" "${RPM_DIR}/repodata/"
fi

rm -rf "${RPM_DIR}/appstream-out" "${RPM_DIR}/compose-root"

# 4. Firmar repomd.xml AL FINAL (después de modifyrepo_c)
gpg --batch --yes --detach-sign --armor "${RPM_DIR}/repodata/repomd.xml"

echo "✅ Repositorio DNF, AppStream y firma GPG generados correctamente."
