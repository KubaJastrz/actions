#!/usr/bin/env bash
set -euo pipefail

: "${GIT_SHA:?GIT_SHA must be set}"
: "${VPS_HOST:?VPS_HOST must be set}"
: "${VPS_USER:?VPS_USER must be set}"
: "${VPS_PORT:?VPS_PORT must be set}"
: "${DEPLOY_DIR:?DEPLOY_DIR must be set}"

cd "${DEPLOY_DIR}"
for file in stack.yml compose.yml; do
  [ -f "${file}" ] || continue
  command -v envsubst >/dev/null || sudo apt-get install -y gettext-base
  # Only GIT_SHA — app ${VARS} stay for op run on the deploy target.
  envsubst '${GIT_SHA}' <"${file}" >"${file}.rendered"
  grep -F "${GIT_SHA}" "${file}.rendered" >/dev/null
  mv "${file}.rendered" "${file}"
done

[ -f site.caddy ] || [ -f compose.yml ] || {
  echo "::error::${DEPLOY_DIR} must contain site.caddy or compose.yml" >&2
  exit 1
}
rsync -az -e "ssh -p ${VPS_PORT}" \
  ./ \
  "${VPS_USER}@${VPS_HOST}:~/"
