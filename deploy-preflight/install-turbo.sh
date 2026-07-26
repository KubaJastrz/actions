#!/usr/bin/env bash
set -euo pipefail

TURBO_VERSION="${TURBO_VERSION:-2.10.5}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl -fsSL "https://registry.npmjs.org/@turbo/linux-64/-/linux-64-${TURBO_VERSION}.tgz" \
  | tar -xz -C "$tmp"
install -m 755 "$tmp/turbo-linux-x64/bin/turbo" /usr/local/bin/turbo
