#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

ssh_key="$SSH_KEY"
if [[ "$ssh_key" != /* ]]; then
    ssh_key="$REPO_ROOT/$ssh_key"
fi
if [[ ! -f "$ssh_key" ]]; then
    echo "error: missing ssh key $ssh_key" >&2
    echo "copy the project key or set SSH_KEY in .env" >&2
    exit 1
fi

cd "$REPO_ROOT"
vagrant up
