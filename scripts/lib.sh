#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="$REPO_ROOT/.env"

if [[ -f "$ENV_FILE" ]]; then
    set -a
    source "$ENV_FILE"
    set +a
fi

CTL1_IP="${CTL1_IP:-192.168.56.20}"
SRV1_IP="${SRV1_IP:-192.168.56.21}"
REGISTRY_HOST="${REGISTRY_HOST:-192.168.56.20}"
REGISTRY_PORT="${REGISTRY_PORT:-5000}"
REGISTRY_NAMESPACE="${REGISTRY_NAMESPACE:-movie-viewer}"
REGISTRY_USER="${REGISTRY_USER:-admin}"
REGISTRY_PASSWORD="${REGISTRY_PASSWORD:-movie-registry}"
GITEA_HTTP_PORT="${GITEA_HTTP_PORT:-3000}"
GITEA_ADMIN="${GITEA_ADMIN:-gitea}"
GITEA_ADMIN_PASSWORD="${GITEA_ADMIN_PASSWORD:-gitea-admin-pass}"
GIT_REPO="${GIT_REPO:-app}"
DB_NAME="${DB_NAME:-movies}"
DB_USER="${DB_USER:-movie}"
DB_PASSWORD="${DB_PASSWORD:-movie}"
FRONTEND_PORT="${FRONTEND_PORT:-80}"
FRONTEND_PUBLIC_URL="${FRONTEND_PUBLIC_URL:-http://$SRV1_IP}"
APP_STACK="${APP_STACK:-app}"
APP_SRC="${APP_SRC:-$REPO_ROOT/../devops-university/src}"

ctl1() {
    ( cd "$REPO_ROOT" && vagrant ssh ctl1 -c "$1" )
}

registry() {
    echo "$REGISTRY_HOST:$REGISTRY_PORT"
}

image_ref() {
    echo "$(registry)/$REGISTRY_NAMESPACE/$1:$2"
}

newest_version() {
    curl -ksS -u "$REGISTRY_USER:$REGISTRY_PASSWORD" \
        "https://$(registry)/v2/$REGISTRY_NAMESPACE/backend/tags/list" \
        | python3 -c 'import sys, json; print(sorted(json.load(sys.stdin).get("tags", []))[-1])' 2>/dev/null || true
}
