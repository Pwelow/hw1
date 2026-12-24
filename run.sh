#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

docker rm -f tarasov-02-web tarasov-02-db 2>/dev/null || true

docker build --build-arg VERSION=2.0 -t tarasov-02/probe:2.0 .

docker volume create tarasov-02-data

docker run -d --name tarasov-02-db \
  -p 8008:3306 \
  -e MARIADB_ROOT_PASSWORD=lab \
  -e MARIADB_DATABASE=lab \
  -v tarasov-02-data:/var/lib/mysql \
  mariadb:11

docker run -d --name tarasov-02-web \
  -p 8006:5002 \
  --add-host host.docker.internal:host-gateway \
  -e APP_PORT=5002 \
  -e MARKER=devlab \
  -e DATABASE_URL=mysql://root:lab@host.docker.internal:8008/lab \
  tarasov-02/probe:2.0

echo "Ожидание готовности базы..."
SECONDS=0
until curl -sf -m 3 http://localhost:8006/notes > /dev/null; do
  if [ "$SECONDS" -ge 60 ]; then
    echo "База не стала доступна за 60 секунд"
    exit 1
  fi
  sleep 2
done

curl -s http://localhost:8006/notes |
  python3 -m json.tool --no-ensure-ascii
