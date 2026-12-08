#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if [[ -n "${1:-}" ]]; then
    APP_VERSION="$1"
elif [[ -z "${APP_VERSION:-}" ]]; then
    APP_VERSION="$(newest_version)"
fi
if [[ -z "$APP_VERSION" ]]; then
    echo "error: no app version found and APP_VERSION not set" >&2
    echo "run build-application first" >&2
    exit 1
fi

compose_b64="$(base64 -w0 "$REPO_ROOT/app/docker-compose.yml")"

remote=$(cat <<EOF
set -e
sudo mkdir -p /opt/app
echo "$compose_b64" | base64 -d | sudo tee /opt/app/docker-compose.yml > /dev/null
echo "$REGISTRY_PASSWORD" | docker login "$(registry)" -u "$REGISTRY_USER" --password-stdin
docker secret ls --format '{{.Name}}' | grep -qx db_password || printf '%s' "$DB_PASSWORD" | docker secret create db_password -
REGISTRY_HOST="$REGISTRY_HOST" REGISTRY_PORT="$REGISTRY_PORT" REGISTRY_NAMESPACE="$REGISTRY_NAMESPACE" APP_VERSION="$APP_VERSION" DB_NAME="$DB_NAME" DB_USER="$DB_USER" FRONTEND_PORT="$FRONTEND_PORT" docker stack deploy --with-registry-auth -c /opt/app/docker-compose.yml "$APP_STACK"
EOF
)

ctl1 "$remote"
