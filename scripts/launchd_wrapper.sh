#!/usr/bin/env bash
# launchd_wrapper.sh — launchd entry point
# Sources secrets from ~/.config/akb2/github-briefing.env (0600) then runs pipeline.
set -euo pipefail

ENV_FILE="$HOME/.config/akb2/github-briefing.env"
if [ ! -f "$ENV_FILE" ]; then
    echo "ERROR: missing env file $ENV_FILE — abort" >&2
    exit 2
fi
# shellcheck source=/dev/null
# The pipeline is a child process. Export every assignment from the env file so
# GITHUB_PAT and the other restored settings actually reach Python.
set -a
source "$ENV_FILE"
set +a

if [ -z "${VAULT_ROOT:-}" ] || [[ "$VAULT_ROOT" != /* ]]; then
    echo "ERROR: VAULT_ROOT must be an absolute path" >&2
    exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
exec bash "$SCRIPT_DIR/daily_github_briefing.sh" --vault-root "$VAULT_ROOT"
