#!/bin/bash
# Uso: ./restore.sh <carpeta-del-respaldo>   (ej: 20261207-030000)
set -euo pipefail
source /opt/proyecto/docker/.env
STAMP="${1:?Indica la carpeta del respaldo, ej: 20261207-030000}"
TMP=/tmp/restore-$STAMP
mkdir -p "$TMP"

aws s3 cp "s3://$BACKUP_BUCKET/backups/$STAMP/" "$TMP/" --recursive

gunzip -c "$TMP"/db-*.sql.gz | docker exec -i nextcloud-db sh -c 'mariadb -u root -p"$MYSQL_ROOT_PASSWORD"'
docker run --rm -v nextcloud-stack_nextcloud_data:/data -v "$TMP":/backup alpine \
  sh -c "cd /data && tar xzf /backup/files-*.tar.gz"

rm -rf "$TMP"
echo "Restauracion de $STAMP completada"
