#!/usr/bin/env bash
set -euo pipefail

: "${GIT_SHA:?GIT_SHA must be set}"
: "${VPS_HOST:?VPS_HOST must be set}"
: "${VPS_USER:?VPS_USER must be set}"
: "${VPS_PORT:?VPS_PORT must be set}"
: "${DEPLOY_DIR:?DEPLOY_DIR must be set}"

cd "${DEPLOY_DIR}"
if [ -f stack.yml ]; then
  command -v envsubst >/dev/null || sudo apt-get install -y gettext-base
  # Only GIT_SHA — app ${VARS} stay for op run on the VPS.
  envsubst '${GIT_SHA}' <stack.yml >stack.rendered.yml
  grep -F "${GIT_SHA}" stack.rendered.yml >/dev/null
  mv stack.rendered.yml stack.yml
fi

test -f site.caddy
rsync -az -e "ssh -p ${VPS_PORT}" \
  ./ \
  "${VPS_USER}@${VPS_HOST}:~/"
