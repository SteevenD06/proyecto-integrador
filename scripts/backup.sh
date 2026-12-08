#!/bin/bash
# Respaldo de la base de datos y de los archivos de Nextcloud hacia S3.
set -euo pipefail
source /opt/proyecto/docker/.env

STAMP=$(date +%Y%m%d-%H%M%S)
TMP=/tmp/backup-$STAMP
mkdir -p "$TMP"

# 1) Base de datos
docker exec nextcloud-db sh -c 'mariadb-dump -u root -p"$MYSQL_ROOT_PASSWORD" --all-databases' \
  | gzip > "$TMP/db-$STAMP.sql.gz"

# 2) Archivos de Nextcloud (volumen)
docker run --rm -v nextcloud-stack_nextcloud_data:/data:ro -v "$TMP":/backup alpine \
  tar czf /backup/files-$STAMP.tar.gz -C /data .

# 3) Subir a S3
aws s3 cp "$TMP/" "s3://$BACKUP_BUCKET/backups/$STAMP/" --recursive

rm -rf "$TMP"
echo "[$(date)] Respaldo $STAMP completado"
