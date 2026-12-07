#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"

if [[ ! -f "$REPO_ROOT/keys/id_ed25519" ]]; then
    echo "error: missing $REPO_ROOT/keys/id_ed25519" >&2
    echo "copy the project key there or set SSH_KEY in .env" >&2
    exit 1
fi

cd "$REPO_ROOT"
vagrant up
