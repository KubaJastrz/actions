#!/usr/bin/env bash
set -euo pipefail

: "${GITHUB_OUTPUT:?GITHUB_OUTPUT must be set}"
: "${PACKAGES:?PACKAGES must be set}"

if [ "${FORCE_DEPLOY:-false}" = "true" ]; then
  echo "Forcing deployment"
  echo "should-deploy=true" >>"$GITHUB_OUTPUT"
  exit 0
fi

if [ "${WORKFLOWS_CHANGED:-false}" = "true" ]; then
  echo "Changes in deploy infra detected, forcing a deployment"
  echo "should-deploy=true" >>"$GITHUB_OUTPUT"
  exit 0
fi

turbo_args=(query affected --exit-code)
for pkg in $PACKAGES; do
  turbo_args+=(--packages "$pkg")
done
if [ -n "${TURBO_BASE:-}" ] && [ "$TURBO_BASE" != "0000000000000000000000000000000000000000" ]; then
  turbo_args+=(--base "$TURBO_BASE")
fi

set +e
turbo "${turbo_args[@]}"
exit_code=$?
set -e

case "$exit_code" in
  0)
    echo "No changes in app, skipping deployment"
    echo "should-deploy=false" >>"$GITHUB_OUTPUT"
    ;;
  1)
    echo "Changes in app detected, proceeding with deployment"
    echo "should-deploy=true" >>"$GITHUB_OUTPUT"
    ;;
  *)
    echo "Failed to query affected packages (exit $exit_code)"
    exit 1
    ;;
esac
