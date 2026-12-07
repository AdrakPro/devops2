#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

VERSION="${1:-$(date +%Y%m%d%H%M%S)}"
build_dir="/tmp/app-build-$VERSION"
reg="$(registry)/$REGISTRY_NAMESPACE"

remote=$(cat <<EOF
set -e
rm -rf "$build_dir"
git clone "http://$GITEA_ADMIN:$GITEA_ADMIN_PASSWORD@$CTL1_IP:$GITEA_HTTP_PORT/$GITEA_ADMIN/$GIT_REPO.git" "$build_dir"
cd "$build_dir"
echo "$REGISTRY_PASSWORD" | docker login "$(registry)" -u "$REGISTRY_USER" --password-stdin
docker build -f Dockerfile.db -t "$reg/db:$VERSION" .
docker build -f Dockerfile.backend -t "$reg/backend:$VERSION" .
docker build -f Dockerfile.frontend --build-arg VITE_API_URL="$FRONTEND_PUBLIC_URL" -t "$reg/frontend:$VERSION" .
docker push "$reg/db:$VERSION"
docker push "$reg/backend:$VERSION"
docker push "$reg/frontend:$VERSION"
rm -rf "$build_dir"
EOF
)

ctl1 "$remote"
echo "$VERSION"
