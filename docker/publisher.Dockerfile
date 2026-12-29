FROM ghcr.io/luiscas24/craft-builder-base:latest

RUN GL_HOST="gitlab.com" \
    && GL_API="api/v4/projects/gitlab-org%2Fcli/releases/permalink/latest" \
    && apt-fast update && apt-fast install -y --no-install-recommends \
    apt-utils cpio dpkg-dev createrepo-c rpm gnupg openssl \
    python3 python3-pip openjdk-21-jre-headless jq appstream appstream-compose signify-openbsd \
    && ln -sf /usr/bin/gpg /usr/bin/gpg2 \
    && pip3 install --no-cache-dir --break-system-packages fdroidserver \
    && GL_URL=$(curl -fsSL "https://${GL_HOST}/${GL_API}" | jq -r '.assets.links[] | select(.name | endswith("_linux_amd64.deb")) | .direct_asset_url') \
    && curl -fsSL "$GL_URL" -o /tmp/glab.deb \
    && dpkg -i /tmp/glab.deb \
    && rm -rf /tmp/* /var/lib/apt/lists/*
