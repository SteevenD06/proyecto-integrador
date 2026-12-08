variable "region" {
  description = "Region de AWS"
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Prefijo para nombrar los recursos"
  type        = string
  default     = "proyecto-integrador"
}

variable "instance_type" {
  description = "Tipo de instancia (elegible en plan free: t3.small, c7i-flex.large, etc.)"
  type        = string
  default     = "t3.small"
}

variable "my_ip_cidr" {
  description = "Tu IP publica en formato CIDR, ej: 203.0.113.10/32 (para SSH, Grafana y Prometheus)"
  type        = string
}

variable "alert_email" {
  description = "Correo que recibira las alertas (SNS)"
  type        = string
}

variable "repo_url" {
  description = "URL publica del repositorio Git que la instancia clonara"
  type        = string
}

variable "public_key_path" {
  description = "Ruta a tu llave publica SSH"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}
