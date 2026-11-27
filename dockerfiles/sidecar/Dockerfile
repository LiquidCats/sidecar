FROM debian:13.4-slim

# Set automatically by buildx / compose (amd64, arm64) — matches Go's tarball naming.
ARG TARGETARCH
ARG GOLANG_VERSION=1.27.4
ARG NODE_MAJOR=24

ENV DEBIAN_FRONTEND=noninteractive \
    GOPATH=/root/go \
    RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/go/bin:/usr/local/cargo/bin:/root/go/bin:$PATH

# Base packages
RUN set -eux; \
    apt-get update; \
    apt-get upgrade -y; \
    apt-get install -y --no-install-recommends \
        git curl wget ca-certificates gnupg unzip less procps \
        build-essential pkg-config \
        fish neovim bat htop zoxide fzf lazygit ripgrep jq \
        openssh-server; \
    rm -rf /var/lib/apt/lists/*

# Docker CLI (daemon comes from host socket), eza, Node.js LTS
RUN set -eux; \
    install -m 0755 -d /etc/apt/keyrings; \
    curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc; \
    curl -fsSL https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | gpg --dearmor -o /etc/apt/keyrings/gierens.gpg; \
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg; \
    chmod a+r /etc/apt/keyrings/*; \
    codename="$(. /etc/os-release && echo "$VERSION_CODENAME")"; \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian ${codename} stable" > /etc/apt/sources.list.d/docker.list; \
    echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" > /etc/apt/sources.list.d/gierens.list; \
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" > /etc/apt/sources.list.d/nodesource.list; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        docker-ce-cli docker-buildx-plugin docker-compose-plugin \
        eza nodejs; \
    rm -rf /var/lib/apt/lists/*

# Go
RUN set -eux; \
    curl -fsSL "https://go.dev/dl/go${GOLANG_VERSION}.linux-${TARGETARCH}.tar.gz" | tar -C /usr/local -xz; \
    go version

# Go tooling for Zed (gopls, Delve) + linters/formatters.
# GOBIN=/usr/local/bin so the golang_deps volume mounted over /root/go never hides them.
RUN set -eux; \
    export GOBIN=/usr/local/bin GOPATH=/tmp/gopath GOCACHE=/tmp/gocache; \
    go install golang.org/x/tools/gopls@latest; \
    go install github.com/go-delve/delve/cmd/dlv@latest; \
    go install mvdan.cc/gofumpt@latest; \
    go install golang.org/x/tools/cmd/goimports@latest; \
    curl -sSfL https://golangci-lint.run/install.sh | sh -s -- -b /usr/local/bin; \
    rm -rf /tmp/gopath /tmp/gocache

# Rust
RUN set -eux; \
    curl -fsSL https://sh.rustup.rs | sh -s -- -y --no-modify-path --profile minimal \
        --component rustfmt,clippy,rust-analyzer; \
    chmod -R a+w "$RUSTUP_HOME" "$CARGO_HOME"; \
    cargo --version

# Oh My Fish + fish as root's login shell (Zed SSH reads env from the login shell)
RUN set -eux; \
    curl -fsSL https://raw.githubusercontent.com/oh-my-fish/oh-my-fish/master/bin/install -o /tmp/omf-install; \
    fish /tmp/omf-install --noninteractive --path=~/.local/share/omf --config=~/.config/omf; \
    rm /tmp/omf-install; \
    chsh -s /usr/bin/fish root

# sshd: key-only auth; baked host keys removed, real ones live in a volume (see entrypoint)
RUN rm -f /etc/ssh/ssh_host_*
COPY sshd.conf /etc/ssh/sshd_config.d/sidecar.conf
COPY sidecar.fish /etc/fish/conf.d/sidecar.fish
COPY config.fish /root/.config/fish/config.fish
COPY --chmod=0755 entrypoint.sh /usr/local/bin/sidecar-entrypoint

ENV SHELL=/usr/bin/fish
EXPOSE 22
ENTRYPOINT ["/usr/local/bin/sidecar-entrypoint"]
CMD ["sleep", "infinity"]
