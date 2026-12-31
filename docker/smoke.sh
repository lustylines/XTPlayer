#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
export MEDIA_DIR="$tmp/media"
export COMPOSE_PROJECT_NAME="xtptest$$"
mkdir "$MEDIA_DIR"
chmod 755 "$tmp" "$MEDIA_DIR"
test ! -e password.txt
trap 'docker compose down -v; rm -f password.txt; rmdir "$MEDIA_DIR" "$tmp"' EXIT
openssl rand -hex 24 > password.txt
# Disposable CI password only. The runner and container UIDs may differ.
chmod 644 password.txt
docker compose up --build --wait --wait-timeout 150 || { docker compose logs
  docker inspect --format '{{json .State.Health}}' "$(docker compose ps -q xtplayer)"
  docker compose exec -T xtplayer sh -c 'cat /proc/net/tcp*; ls -l /opt/xtplayer/usr/bin/www/index.html; curl -sS -v -o /dev/null http://127.0.0.1:8080/'
  exit 1; }
docker compose exec -T xtplayer test -r /run/secrets/web_password
docker compose exec -T xtplayer test -w /config
docker compose exec -T xtplayer test ! -w /media/xtplayer
docker compose restart
docker compose up --wait --wait-timeout 150
