# sidecar

A dev container you can start on any new machine with one command. It comes with Go, Node.js, and Rust toolchains, and with Zed configs for Go development inside the container.

## Quickstart

```shell
git clone <repo-url> ~/Code/sidecar
cd ~/Code/sidecar
bin/sidecar up          # sidecar only
bin/sidecar up all      # sidecar + databases + Kafka
bin/sidecar shell       # fish shell inside
```

On first run, `up` does two things:
- It creates `.env` from `.env.example`. Change the passwords in it.
- It copies `~/.ssh/*.pub` into `.ssh-keys/` (gitignored) so you can log in over SSH.

The parent directory of this repo (`WORKSPACE_DIR`, default `..`) is mounted at `/development`. Clone the repo next to your projects, or set `WORKSPACE_DIR` in `.env`.

## Zed + Go

### 1. Add the configs to a project

```shell
bin/sidecar init ~/Code/my-go-service
```

This adds the following files. Existing files are never overwritten.

| File | What it does |
|------|--------------|
| `.zed/settings.json` | gopls: gofumpt, staticcheck, inlay hints, code lenses, extra analyses. Also format and organize imports on save. |
| `.zed/tasks.json` | `go run`, `go test` (all, race, test at cursor), `golangci-lint`, `go mod tidy`, `go generate` |
| `.zed/debug.json` | Delve configs: debug the main package, debug the test at cursor (`F4`) |
| `.devcontainer/devcontainer.json` | Points at this repo's compose file, with the workspace folder set to `/development/<project>` |

The project must be inside `WORKSPACE_DIR`.

### 2a. Connect with a Dev Container

Open the project in Zed and choose **Open in Container** (or use **Project: Open Remote → Dev Container**). This starts only the `sidecar` service. Start the other services with `bin/sidecar up all`.

> Zed's Dev Container support is still marked "in development". If it fails, use SSH.

### 2b. Connect with SSH (fallback that always works)

```shell
bin/sidecar up
bin/sidecar zed-ssh     # prints the snippet for ~/.config/zed/settings.json
```

Then use **Project: Open Remote → 127.0.0.1:2222** and open `/development/<project>`. SSH accepts keys only, and it listens on localhost only. The host key is stored in a volume, so rebuilding the image doesn't trigger known_hosts warnings.

The same `devcontainer.json` also works with VS Code and JetBrains.

## What's inside

- **Go** 1.27 with `gopls`, `dlv`, `gofumpt`, `goimports`, and `golangci-lint`. The tools are in `/usr/local/bin`. The module cache is kept in the `golang_deps` volume.
- **Node.js** LTS (24) with npm
- **Rust** (rustup) with `rustfmt`, `clippy`, and `rust-analyzer`
- **Docker CLI** with buildx and compose, using the host's socket
- fish + Oh My Fish, neovim, lazygit, eza, bat, zoxide, fzf, ripgrep, jq, htop

The image is multi-arch (amd64/arm64). Versions are set with build args in `docker-compose.yml` and `dockerfiles/sidecar/Dockerfile`.

## Services (`bin/sidecar up all`)

| Service | Port |
|---------|------|
| sidecar | 8080 (app), 127.0.0.1:2222 (SSH) |
| PostgreSQL 18 | 5432 |
| MySQL 9 | 127.0.0.1:3306 |
| Redis 8 | 127.0.0.1:6379 |
| Kafka 4 (KRaft) | 127.0.0.1:9094 (inside the container network: `kafka:9092`) |
| Kafbat UI | 127.0.0.1:8088 |

Inside the sidecar, reach services by name: `postgres`, `mysql`, `redis`, `kafka`.

## Commands

```
bin/sidecar up | up all | down | shell | ssh | init <dir> | zed-ssh
bash tests/init_test.sh   # self-check for init
```

Remove everything, including volumes: `docker compose down -v`.

## License

[MIT](LICENSE)
