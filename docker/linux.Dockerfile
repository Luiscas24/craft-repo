FROM ghcr.io/luiscas24/craft-builder-base:latest

ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH

RUN RUSTUP_HOST="sh.rustup.rs" \
    && apt-fast update && apt-fast install -y --no-install-recommends \
    python3 pkg-config build-essential \
    libgl1-mesa-dev libegl1-mesa-dev libxkbcommon-dev libgtk-3-dev \
    rpm ruby ruby-dev \
    && gem install --no-document fpm \
    && curl --proto '=https' --tlsv1.2 -sSf "https://${RUSTUP_HOST}" | sh -s -- -y --default-toolchain stable --profile minimal \
    && cargo install cargo-deb \
    && rm -rf /usr/local/cargo/registry /usr/local/cargo/git /tmp/* /var/lib/apt/lists/*
