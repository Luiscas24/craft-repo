FROM ghcr.io/luiscas24/craft-builder-base:latest

ENV JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64 \
    PATH=/usr/lib/jvm/java-21-openjdk-amd64/bin:$PATH

RUN GL_HOST="gitlab.com" \
    && GL_API="api/v4/projects/gitlab-org%2Fcli/releases/permalink/latest" \
    && apt-fast update && apt-fast install -y --no-install-recommends \
    apt-utils cpio dpkg-dev createrepo-c rpm gnupg openssl \
    python3 python3-pip openjdk-21-jdk-headless apksigner jq appstream appstream-compose signify-openbsd \
    && ln -sf /usr/bin/gpg /usr/bin/gpg2 \
    && ln -sf /usr/bin/signify-openbsd /usr/local/bin/signify \
    && pip3 install --no-cache-dir --break-system-packages fdroidserver \
    && GL_URL=$(curl -fsSL "https://${GL_HOST}/${GL_API}" | jq -r '.assets.links[] | select(.name | endswith("_linux_amd64.deb")) | .direct_asset_url') \
    && curl -fsSL "$GL_URL" -o /tmp/glab.deb \
    && dpkg -i /tmp/glab.deb \
    && rm -rf /tmp/* /var/lib/apt/lists/*
