FROM ghcr.io/luiscas24/craft-builder-base:latest

RUN apt-fast update && apt-fast install -y --no-install-recommends \
    dpkg-dev createrepo-c rpm gnupg openssl \
    python3 python3-pip openjdk-21-jre-headless jq appstream appstream-compose signify-openbsd \
    && pip3 install --no-cache-dir --break-system-packages fdroidserver \
    && GL_URL=$(curl -fsSL "https://gitlab.com" \

       | jq -r '.assets.links[] | select(.name | endswith("_linux_amd64.deb")) | .direct_asset_url') \
    && curl -fsSL "$GL_URL" -o /tmp/glab.deb \
    && dpkg -i /tmp/glab.deb \
    && rm -rf /tmp/* /var/lib/apt/lists/*
