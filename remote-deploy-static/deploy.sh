#!/usr/bin/env bash
set -euo pipefail

: "${VPS_HOST:?VPS_HOST must be set}"
: "${VPS_USER:?VPS_USER must be set}"
: "${VPS_PORT:?VPS_PORT must be set}"

REPO="${VPS_USER#gh-}"
ssh -p "${VPS_PORT}" "${VPS_USER}@${VPS_HOST}" \
  "sudo /usr/local/sbin/vps-install-site '${REPO}' && sudo /usr/local/sbin/vps-static-deploy '${REPO}'"
