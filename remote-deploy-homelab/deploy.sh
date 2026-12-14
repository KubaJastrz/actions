#!/usr/bin/env bash
set -euo pipefail

: "${VPS_HOST:?VPS_HOST must be set}"
: "${VPS_USER:?VPS_USER must be set}"
: "${VPS_PORT:?VPS_PORT must be set}"
: "${DEPLOY_DIR:?DEPLOY_DIR must be set}"

REPO="${VPS_USER#gh-}"
CMD="sudo /usr/local/sbin/vps-homelab-deploy '${REPO}'"
# Exposed homelab app: route the edge only after the app started.
if [ -f "${DEPLOY_DIR}/site.caddy" ]; then
  CMD="${CMD} && sudo /usr/local/sbin/vps-install-site '${REPO}'"
fi

ssh -p "${VPS_PORT}" "${VPS_USER}@${VPS_HOST}" "${CMD}"
