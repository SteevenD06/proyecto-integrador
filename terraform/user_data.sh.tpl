#!/bin/bash
# Se ejecuta una sola vez al crear la instancia (cloud-init). Log: /var/log/user-data.log
set -euxo pipefail
exec > >(tee /var/log/user-data.log) 2>&1
export DEBIAN_FRONTEND=noninteractive

# 1) Paquetes base y Docker
apt-get update -y
apt-get install -y docker.io docker-compose-v2 git unzip curl cron
systemctl enable --now docker

# 2) AWS CLI v2 (para los respaldos a S3)
curl -s https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o /tmp/awscliv2.zip
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install

# 3) Codigo del proyecto
git clone ${repo_url} /opt/proyecto

# 4) IP publica (IMDSv2) y archivo .env con las credenciales generadas
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
PUBLIC_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/public-ipv4)

cat > /opt/proyecto/docker/.env <<ENVEOF
DB_ROOT_PASSWORD=${db_root_pass}
DB_PASSWORD=${db_pass}
NC_ADMIN_USER=admin
NC_ADMIN_PASSWORD=${nc_admin_pass}
GRAFANA_PASSWORD=${grafana_pass}
PUBLIC_HOST=$PUBLIC_IP
BACKUP_BUCKET=${bucket}
ENVEOF
chmod 600 /opt/proyecto/docker/.env

# 5) Alertmanager -> SNS
sed -i "s|TOPIC_ARN_PLACEHOLDER|${sns_topic_arn}|; s|REGION_PLACEHOLDER|${region}|" /opt/proyecto/docker/monitoring/alertmanager.yml

# 6) Levantar todos los contenedores
cd /opt/proyecto/docker
docker compose up -d

# 7) Respaldo diario a las 03:00
chmod +x /opt/proyecto/scripts/*.sh
echo "0 3 * * * root /opt/proyecto/scripts/backup.sh >> /var/log/backup.log 2>&1" > /etc/cron.d/backup-nextcloud
