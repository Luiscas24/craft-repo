FROM ghcr.io/luiscas24/craft-builder-base:latest

ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH \
    SDKROOT=/opt/macos-sdk/MacOSX11.3.sdk \
    MACOSX_DEPLOYMENT_TARGET=11.0

RUN apt-fast update && apt-fast install -y --no-install-recommends \
    python3 python3-pip xz-utils clang llvm \
    && pip3 install --no-cache-dir --break-system-packages ziglang cargo-zigbuild \
    && curl --proto '=https' --tlsv1.2 -sSf https://rustup.rs | sh -s -- -y --default-toolchain stable --profile minimal \
    && rustup target add x86_64-apple-darwin aarch64-apple-darwin \
    && mkdir -p /opt/macos-sdk \
    && curl -fsSL "https://github.com" \
       | tar -xJ -C /opt/macos-sdk \
    && rm -rf /usr/local/cargo/registry /usr/local/cargo/git /tmp/* /var/lib/apt/lists/*
