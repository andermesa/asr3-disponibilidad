#!/usr/bin/env bash
set -euo pipefail
cd /opt/app
source /opt/pyenv/bin/activate
python manage.py migrate --noinput
python manage.py collectstatic --noinput || true
exec gunicorn monitoring.wsgi:application --bind 0.0.0.0:8080 --workers 2 --threads 2 --timeout 60
