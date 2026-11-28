#!/usr/bin/env bash
set -euo pipefail

: "${PLATFORMS:?PLATFORMS must be set}"
: "${GITHUB_REPOSITORY:?GITHUB_REPOSITORY must be set}"
: "${GITHUB_OUTPUT:?GITHUB_OUTPUT must be set}"
: "${RUNNER_ARCH:?RUNNER_ARCH must be set}"

case "${RUNNER_ARCH}" in
  X64) native=linux/amd64 ;;
  ARM64) native=linux/arm64 ;;
  *) native= ;;
esac

needs_qemu=false
[ "${PLATFORMS}" = "${native}" ] || needs_qemu=true

{
  echo "image=ghcr.io/${GITHUB_REPOSITORY,,}"
  echo "needs-qemu=${needs_qemu}"
} >>"${GITHUB_OUTPUT}"
