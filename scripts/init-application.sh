#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if [[ ! -d "$APP_SRC" ]]; then
    echo "error: app source not found at $APP_SRC" >&2
    echo "set APP_SRC in .env" >&2
    exit 1
fi

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

cp -r "$APP_SRC"/. "$workdir/"
rm -rf "$workdir/.git"
cp "$REPO_ROOT/app/Dockerfile.db" \
   "$REPO_ROOT/app/Dockerfile.backend" \
   "$REPO_ROOT/app/Dockerfile.frontend" \
   "$REPO_ROOT/app/entrypoint.sh" \
   "$REPO_ROOT/app/nginx.conf" \
   "$workdir/"

cd "$workdir"
git init -q -b main
git add .
git -c user.name=init -c user.email=init@localhost commit -q -m "Initial import"

gitea_api="http://$CTL1_IP:$GITEA_HTTP_PORT/api/v1"
http_code=$(curl -sS -o /dev/null -w '%{http_code}' \
    -u "$GITEA_ADMIN:$GITEA_ADMIN_PASSWORD" \
    -X POST "$gitea_api/user/repos" \
    -H 'Content-Type: application/json' \
    -d "{\"name\":\"$GIT_REPO\",\"auto_init\":false,\"private\":false}")
if [[ "$http_code" != "201" && "$http_code" != "409" ]]; then
    echo "error: gitea repo create failed with http $http_code" >&2
    exit 1
fi

git push -f "http://$GITEA_ADMIN:$GITEA_ADMIN_PASSWORD@$CTL1_IP:$GITEA_HTTP_PORT/$GITEA_ADMIN/$GIT_REPO.git" main
