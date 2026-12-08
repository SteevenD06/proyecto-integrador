output "public_ip" {
  value = aws_instance.server.public_ip
}

output "nextcloud_url" {
  value = "http://${aws_instance.server.public_ip}"
}

output "grafana_url" {
  value = "http://${aws_instance.server.public_ip}:3000"
}

output "prometheus_url" {
  value = "http://${aws_instance.server.public_ip}:9090"
}

output "backup_bucket" {
  value = aws_s3_bucket.backups.bucket
}

output "nextcloud_admin_password" {
  value     = random_password.nc_admin.result
  sensitive = true
}

output "grafana_admin_password" {
  value     = random_password.grafana.result
  sensitive = true
}
