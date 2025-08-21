variable "cluster_identifier" { type = string }
variable "vpc_id"            { type = string }
variable "private_subnet_ids" { type = list(string) }

variable "db_security_group_ids" {
  type        = list(string)
  description = "SGs to attach to cluster/instances"
}

variable "kms_key_id" { type = string }

variable "db_name" {
  type        = string
  description = "Initial Postgres database name"
}

variable "master_username" { type = string }

variable "master_password_secret_arn" {
  type        = string
  description = "Secrets Manager ARN where master password is stored"
}

variable "engine_version" {
  type        = string
  description = "Aurora Postgres engine version compatible with Babelfish"
}

variable "instance_class" { type = string }
variable "reader_count"   { type = number }
variable "backup_retention_days" { type = number }

variable "performance_insights"       { type = bool }
variable "enable_enhanced_monitoring" { type = bool }
variable "monitoring_interval"        { type = number }

variable "tds_port"  { type = number, default = 1433 }
variable "pg_port"   { type = number, default = 5432 }
variable "force_ssl" { type = bool,   default = true }

variable "apply_immediately" { type = bool, default = false }

variable "tags" {
  type    = map(string)
  default = {}
}
