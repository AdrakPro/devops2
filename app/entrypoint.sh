#!/bin/sh
set -e
export DATABASE_URL="postgresql+psycopg2://${DB_USER}:$(cat /run/secrets/db_password)@${DB_HOST}:${DB_PORT}/${DB_NAME}"
exec uvicorn app.main:app --host 0.0.0.0 --port 8000
