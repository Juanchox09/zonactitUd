#!/usr/bin/env bash
# Lo ejecuta cron en el servidor (docs/despliegue-aws.md): trae la rama actual y reconstruye si cambió.
set -euo pipefail
cd "$(dirname "$0")/.."

exec 9>/tmp/actitud-despliegue.lock
flock -n 9 || exit 0   # ya hay una actualización en curso

git pull --quiet --ff-only
version=$(git rev-parse HEAD)
# Se anota solo al terminar bien: si la construcción falla, se reintenta en la siguiente vuelta.
[ "$version" = "$(cat .desplegado 2>/dev/null || true)" ] && exit 0

docker compose -f docker-compose.prod.yml up -d --build
echo "$version" > .desplegado
echo "$(date -Is) desplegado $version"
