#!/bin/bash
set -eux
apt-get update -y
apt-get install -y git python3-venv postgresql-client
python3 -m venv /opt/pyenv
source /opt/pyenv/bin/activate
pip install --upgrade pip
mkdir -p /opt/app
cd /opt/app
git clone --branch ${branch} ${repo_url} /opt/app || true
pip install -r app/requirements.txt
for i in {1..30}; do if pg_isready -h ${db_endpoint} -p 5432; then break; fi; sleep 5; done
export DATABASE_URL=postgresql://${db_username}:${db_password}@${db_endpoint}:5432/${db_name}
export DJANGO_SECRET_KEY=auto-generated
chmod +x app/run.sh
nohup app/run.sh > /var/log/app.log 2>&1 &
