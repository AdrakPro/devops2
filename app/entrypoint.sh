#!/bin/sh
set -e
export DATABASE_URL="postgresql+psycopg2://${DB_USER}:$(cat /run/secrets/db_password)@${DB_HOST}:${DB_PORT}/${DB_NAME}"
python - <<'PY'
import os
import time
from sqlalchemy import create_engine
for _ in range(60):
    try:
        create_engine(os.environ["DATABASE_URL"]).connect().close()
        break
    except Exception:
        time.sleep(2)
PY
exec uvicorn app.main:app --host 0.0.0.0 --port 8000
