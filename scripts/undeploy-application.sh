#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/lib.sh"

if [[ "${1:-}" == "--purge" ]]; then
    ctl1 "docker stack rm $APP_STACK; docker secret rm db_password || true; docker volume rm ${APP_STACK}_db_data || true"
else
    ctl1 "docker stack rm $APP_STACK"
fi
