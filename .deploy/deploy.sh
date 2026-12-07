#!/usr/bin/env bash
# Set up or update the self-hosted Traindle on jacksbox. Run: .deploy/deploy.sh   (idempotent)
# Clones the repo on the server if needed, copies config, builds, starts nginx, adds the update cron.
set -euo pipefail
HOST=jack@192.168.1.100
DIR=traindle
REPO=https://github.com/jack-sleath/traindle.git
cd "$(dirname "$0")"
SSH="ssh -o BatchMode=yes -o ConnectTimeout=5 $HOST"

$SSH "mkdir -p ~/$DIR && { [ -d ~/$DIR/src/.git ] || git clone -q $REPO ~/$DIR/src; }"
scp -q -o BatchMode=yes docker-compose.yml nginx.conf update.sh "$HOST:$DIR/"
$SSH "cd ~/$DIR && chmod +x update.sh && FORCE=1 ./update.sh && docker compose up -d && docker compose exec -T web nginx -s reload
CRON='*/5 * * * * \$HOME/$DIR/update.sh >> \$HOME/$DIR/update.log 2>&1 # $DIR deploy-on-push'
crontab -l | grep -qF '$DIR deploy-on-push' || (crontab -l; echo \"\$CRON\") | crontab -"
echo "Deployed: http://192.168.1.100:8097"
