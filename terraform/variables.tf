variable "subscription_id" {
  description = "Id. de la suscripción de Azure"
  type        = string
}

variable "client_id" {
  description = "Application (client) ID del Service Principal"
  type        = string
}

variable "client_secret" {
  description = "Secreto del Service Principal (nunca subirlo a GitHub)"
  type        = string
  sensitive   = true
}

variable "tenant_id" {
  description = "Directory (tenant) ID"
  type        = string
}

variable "sufijo" {
  description = "Tu CI o teléfono: hace únicos los nombres de los recursos (solo números/minúsculas)"
  type        = string
}

variable "sql_admin_login" {
  description = "Usuario administrador del servidor SQL"
  type        = string
}

variable "sql_admin_password" {
  description = "Contraseña del administrador SQL (mínimo 8 caracteres, mayúscula, minúscula, número y símbolo)"
  type        = string
  sensitive   = true
}

variable "location" {
  description = "Región de Azure"
  type        = string
  default     = "brazilsouth"
}
