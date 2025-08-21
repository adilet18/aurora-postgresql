variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "us-east-1"
}

variable "vpc_id" {
  type        = string
  description = "VPC for Aurora"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Private subnet IDs for DB subnet group (>=2 AZs)"
}

variable "kms_key_id" {
  type        = string
  description = "KMS key ID/ARN for storage encryption"
}

variable "db_admin_username" {
  type        = string
  description = "Master username"
  default     = "dbadmin"
}

variable "allow_admin_cidrs" {
  type        = list(string)
  description = "Admin/bastion CIDRs allowed to access DB"
  default     = []
}

variable "dms_security_group_id" {
  type        = string
  description = "DMS replication instance SG that needs DB access"
}

variable "cluster_identifier" {
  type        = string
  default     = "dm-aurora-bb-dev"
}

variable "db_name" {
  type        = string
  description = "Initial Postgres database name (for Postgres side)"
  default     = "appdb"
}

variable "engine_version" {
  type        = string
  description = "Aurora Postgres engine version compatible with Babelfish"
  default     = "15" # keep as major or specific minor as needed
}

variable "instance_class" {
  type        = string
  default     = "db.r6g.large"
}

variable "reader_count" {
  type        = number
  default     = 1
}

variable "backup_retention_days" {
  type        = number
  default     = 7
}

variable "performance_insights" {
  type        = bool
  default     = true
}

variable "enable_enhanced_monitoring" {
  type        = bool
  default     = true
}

variable "monitoring_interval" {
  type        = number
  default     = 60
}
