FROM ghcr.io/luiscas24/craft-builder-base:latest

ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH \
    SDKROOT=/opt/macos-sdk/MacOSX11.3.sdk \
    MACOSX_DEPLOYMENT_TARGET=11.0

RUN RUSTUP_HOST="sh.rustup.rs" \
    && GH_HOST="github.com" \
    && RAW_SUB="raw" \
    && GH_DOM="githubusercontent.com" \
    && TC_PATH="AlienTechSoftware/notecraft/main/rust-toolchain.toml" \
    && SDK_PATH="phracker/MacOSX-SDKs/releases/download/11.3/MacOSX11.3.sdk.tar.xz" \
    && apt-fast update && apt-fast install -y --no-install-recommends \
    python3 python3-pip xz-utils clang llvm \
    && pip3 install --no-cache-dir --break-system-packages ziglang cargo-zigbuild \
    && curl --proto '=https' --tlsv1.2 -sSf "https://${RUSTUP_HOST}" | sh -s -- -y --default-toolchain stable --profile minimal \
    && curl -fsSL "https://${RAW_SUB}.${GH_DOM}/${TC_PATH}" -o /tmp/rust-toolchain.toml \
    && (cd /tmp && rustup show active-toolchain && rustup target add x86_64-apple-darwin aarch64-apple-darwin) \
    && mkdir -p /opt/macos-sdk \
    && curl -fsSL "https://${GH_HOST}/${SDK_PATH}" | tar -xJ -C /opt/macos-sdk \
    && rm -rf /tmp/* /usr/local/cargo/registry /usr/local/cargo/git /var/lib/apt/lists/*
