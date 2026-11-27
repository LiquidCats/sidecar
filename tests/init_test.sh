#!/usr/bin/env bash
# Self-check for `bin/sidecar init`. Run: bash tests/init_test.sh
set -euo pipefail

SIDECAR="$(cd "$(dirname "$0")/.." && pwd -P)/bin/sidecar"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/ws/group/proj/.zed" "$tmp/outside"
ws="$(cd "$tmp/ws" && pwd -P)"
echo '{"keep":true}' > "$tmp/ws/group/proj/.zed/settings.json"

fail() { echo "FAIL: $*" >&2; exit 1; }

WORKSPACE_DIR="$ws" "$SIDECAR" init "$tmp/ws/group/proj" >/dev/null

dc="$tmp/ws/group/proj/.devcontainer/devcontainer.json"
for f in "$dc" "$tmp/ws/group/proj/.zed/tasks.json" "$tmp/ws/group/proj/.zed/debug.json"; do
  [ -f "$f" ] || fail "missing $f"
done
grep -q '"workspaceFolder": "/development/group/proj"' "$dc" || fail "wrong workspaceFolder"
grep -q "\"dockerComposeFile\": \"$(dirname "$(dirname "$SIDECAR")")/docker-compose.yml\"" "$dc" || fail "wrong dockerComposeFile"
grep -q '__' "$dc" && fail "placeholder left in $dc"
grep -q '"keep":true' "$tmp/ws/group/proj/.zed/settings.json" || fail "existing settings.json overwritten"

if WORKSPACE_DIR="$ws" "$SIDECAR" init "$tmp/outside" >/dev/null 2>&1; then
  fail "init outside WORKSPACE_DIR should fail"
fi

echo "ok"
