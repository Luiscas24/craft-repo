FROM ghcr.io/luiscas24/craft-builder-base:latest

ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64 \
    ANDROID_HOME=/opt/android-sdk \
    ANDROID_SDK_ROOT=/opt/android-sdk \
    PATH=/usr/local/cargo/bin:/usr/lib/jvm/java-21-openjdk-amd64/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:$PATH

COPY .android-cmdline-tools/latest /opt/android-sdk/cmdline-tools/latest

RUN RUSTUP_HOST="sh.rustup.rs" \
    && GH_HOST="github.com" \
    && apt-fast update && apt-fast install -y --no-install-recommends \
    python3 unzip openjdk-21-jdk-headless build-essential pkg-config \
    && curl --proto '=https' --tlsv1.2 -sSf "https://${RUSTUP_HOST}" | sh -s -- -y --default-toolchain stable --profile minimal \
    && git clone --depth 1 "https://${GH_HOST}/AlienTechSoftware/notecraft.git" /tmp/notecraft \
    && touch /tmp/gh_env /tmp/gh_path \
    && GITHUB_ENV=/tmp/gh_env GITHUB_PATH=/tmp/gh_path bash /tmp/notecraft/android/ci-setup.sh \
    && cat /tmp/gh_env >> /etc/environment \
    && rm -rf /tmp/notecraft /tmp/gh_env /tmp/gh_path /usr/local/cargo/registry /usr/local/cargo/git /tmp/* /var/lib/apt/lists/*
