#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

purge=0
if [[ "${1:-}" == "--purge" ]]; then
    purge=1
elif [[ -n "${1:-}" ]]; then
    echo "usage: $0 [--purge]" >&2
    exit 2
fi

if [[ "$purge" == "1" ]]; then
    remote=$(cat <<EOF
docker stack rm $APP_STACK || true
for i in \$(seq 1 30); do
    docker stack ps $APP_STACK --format '{{.Name}}' 2>/dev/null | grep -q . || break
    sleep 2
done
docker secret rm db_password || true
EOF
)
    ctl1 "$remote"
    ( cd "$REPO_ROOT" && vagrant ssh srv1 -c "docker volume rm ${APP_STACK}_db_data || true" )
else
    ctl1 "docker stack rm $APP_STACK"
fi
