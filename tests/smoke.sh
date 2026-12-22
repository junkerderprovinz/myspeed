#!/bin/sh
# Boots the image and waits until MySpeed answers on its API and web page.
set -eu
img=$1
name=myspeed-smoke-$$
trap 'docker logs "$name" 2>&1 | tail -20; docker rm -f -v "$name" >/dev/null' EXIT
docker run -d --name "$name" "$img" >/dev/null
get() { docker exec "$name" wget -qO- "http://127.0.0.1:5216$1"; }
i=0
until get /api/info/version 2>/dev/null | grep -q '"local"'; do
  i=$((i + 1))
  [ "$i" -lt 60 ] || { echo "MySpeed did not answer within 60 seconds"; exit 1; }
  sleep 1
done
get / | grep -q '<title>MySpeed</title>'
get /api/config | grep -q '"cron"'
echo "smoke test passed"
