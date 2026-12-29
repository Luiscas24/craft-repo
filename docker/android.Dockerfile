FROM ghcr.io/luiscas24/craft-builder-base:latest

ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    ANDROID_HOME=/opt/android-sdk \
    ANDROID_SDK_ROOT=/opt/android-sdk \
    PATH=/usr/local/cargo/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:$PATH

RUN apt-fast update && apt-fast install -y --no-install-recommends \
    python3 unzip openjdk-21-jdk-headless build-essential pkg-config \
    && curl --proto '=https' --tlsv1.2 -sSf https://rustup.rs | sh -s -- -y --default-toolchain stable --profile minimal \
    && mkdir -p /opt/android-sdk \
    && git clone --depth 1 https://github.com /tmp/notecraft \
    && bash /tmp/notecraft/android/ci-setup.sh \
    && rm -rf /tmp/notecraft /usr/local/cargo/registry /usr/local/cargo/git /tmp/* /var/lib/apt/lists/*
