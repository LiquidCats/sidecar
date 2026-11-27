# Docker ENV doesn't reach SSH sessions; mirror it here so Zed's SSH remote finds go/gopls/dlv/cargo.
set -gx GOPATH /root/go
set -gx RUSTUP_HOME /usr/local/rustup
set -gx CARGO_HOME /usr/local/cargo
fish_add_path --global --path /usr/local/go/bin /usr/local/cargo/bin /root/go/bin
