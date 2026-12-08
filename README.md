# Proyecto integrador - Nextcloud en AWS con Docker, Terraform y Prometheus/Grafana

Despliegue automatizado de Nextcloud (servicio) con monitoreo (Prometheus + Grafana + node-exporter + cAdvisor + Alertmanager)
sobre una instancia EC2, creada con Terraform. Los respaldos van a S3 y las alertas a SNS (correo).

## Estructura
- `terraform/`  Infraestructura AWS (EC2, Security Group, IAM, S3, SNS) y `user_data` (Bash).
- `docker/`     `docker-compose.yml` y configuracion de Nginx y monitoreo.
- `scripts/`    `backup.sh` y `restore.sh`.
- `docs/`       Documentacion y evidencias.

## Prueba local (Entrega 2)
```bash
cd docker
cp .env.example .env      # edita las contrasenas
docker compose up -d
# Nextcloud: http://localhost   Grafana: http://localhost:3000   Prometheus: http://localhost:9090
```
En local, `alertmanager` mostrara errores de SNS porque no hay rol IAM; es normal (el resto funciona).

## Despliegue en AWS (Entrega 3)
```bash
aws configure
cd terraform
cp terraform.tfvars.example terraform.tfvars   # completa tus datos
terraform init
terraform plan
terraform apply
terraform output nextcloud_url
terraform output -raw nextcloud_admin_password
```
Confirma el correo de suscripcion de SNS (llega a `alert_email`) para recibir alertas.

## Al terminar
```bash
terraform destroy   # elimina todo y evita consumir creditos
```
