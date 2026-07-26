#!/usr/bin/env bash
set -euo pipefail

echo "Stopping SSH agent"
ssh-agent -k 2>/dev/null || echo "SSH agent already stopped"

if [[ -d "${HOME}/.ssh" ]]; then
  echo "Removing ${HOME}/.ssh"
  rm -rf "${HOME}/.ssh"
fi
