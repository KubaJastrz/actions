#!/usr/bin/env bash
set -euo pipefail

eval "$(ssh-agent -s)"
echo "SSH_AUTH_SOCK=$SSH_AUTH_SOCK" >> "$GITHUB_ENV"
echo "SSH_AGENT_PID=$SSH_AGENT_PID" >> "$GITHUB_ENV"
printf '%s\n' "$SSH_PRIVATE_KEY" | ssh-add -
ssh-add -l
