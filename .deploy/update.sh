#!/usr/bin/env bash
# Pull the repo and rebuild the site if main moved (or FORCE=1). Run by cron every 5 minutes.
set -euo pipefail
cd "$(dirname "$0")"
exec 9>.update.lock; flock -n 9 || exit 0
git -C src fetch -q origin
if [ "$(git -C src rev-parse HEAD)" = "$(git -C src rev-parse '@{u}')" ] && [ -d www ] && [ -z "${FORCE:-}" ]; then exit 0; fi
git -C src merge -q --ff-only '@{u}'
echo "$(date -Is) building $(git -C src log -1 --format='%h %s')"
docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -v "$PWD/src:/app" -w /app node:24-alpine \
  sh -c 'npm ci --no-audit --no-fund --loglevel=error && npm run build'
mkdir -p www
rsync -a --delete src/out/ www/
echo "$(date -Is) deployed"
