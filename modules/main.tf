locals {
  cluster_pg_family = "aurora-postgresql${var.engine_version}"
}

# Read master password at apply-time
data "aws_secretsmanager_secret_version" "master" {
  secret_id = var.master_password_secret_arn
}

# Subnet group
resource "aws_db_subnet_group" "this" {
  name       = "${var.cluster_identifier}-subnets"
  subnet_ids = var.private_subnet_ids
  tags       = merge(var.tags, { Name = "${var.cluster_identifier}-subnets" })
}

# Cluster Parameter Group (Babelfish + SSL)
resource "aws_rds_cluster_parameter_group" "this" {
  name        = "${var.cluster_identifier}-cluster-pg"
  family      = local.cluster_pg_family
  description = "Cluster PG for Babelfish"

  parameter {
    name  = "rds.babelfish_status"
    value = "on"
  }

  parameter {
    name  = "rds.babelfish_tds_port"
    value = tostring(var.tds_port)
  }

  # Enforce SSL
  parameter {
    name  = "rds.force_ssl"
    value = var.force_ssl ? "1" : "0"
  }

  tags = merge(var.tags, { Name = "${var.cluster_identifier}-cluster-pg" })
}

# Instance Parameter Group (you can add per-instance params if needed)
resource "aws_db_parameter_group" "this" {
  name        = "${var.cluster_identifier}-db-pg"
  family      = local.cluster_pg_family
  description = "Instance PG for Aurora PostgreSQL"

  tags = merge(var.tags, { Name = "${var.cluster_identifier}-db-pg" })
}

# Cluster
resource "aws_rds_cluster" "this" {
  cluster_identifier      = var.cluster_identifier
  engine                  = "aurora-postgresql"
  engine_version          = var.engine_version
  database_name           = var.db_name
  master_username         = var.master_username
  master_password         = data.aws_secretsmanager_secret_version.master.secret_string

  db_subnet_group_name         = aws_db_subnet_group.this.name
  vpc_security_group_ids       = var.db_security_group_ids
  storage_encrypted            = true
  kms_key_id                   = var.kms_key_id
  backup_retention_period      = var.backup_retention_days
  preferred_backup_window      = "04:00-06:00"
  preferred_maintenance_window = "sun:07:00-sun:09:00"

  enabled_cloudwatch_logs_exports = ["postgresql"]

  apply_immediately           = var.apply_immediately
  deletion_protection         = true
  copy_tags_to_snapshot       = true
  iam_database_authentication_enabled = false

  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.this.name

  tags = merge(var.tags, { Name = var.cluster_identifier })
}

# Writer instance
resource "aws_rds_cluster_instance" "writer" {
  identifier              = "${var.cluster_identifier}-writer-1"
  cluster_identifier      = aws_rds_cluster.this.id
  instance_class          = var.instance_class
  engine                  = aws_rds_cluster.this.engine
  engine_version          = aws_rds_cluster.this.engine_version
  db_parameter_group_name = aws_db_parameter_group.this.name
  monitoring_interval     = var.enable_enhanced_monitoring ? var.monitoring_interval : 0
  performance_insights_enabled = var.performance_insights
  publicly_accessible     = false

  apply_immediately = var.apply_immediately

  tags = merge(var.tags, { Role = "writer" })
}

# Reader instances
resource "aws_rds_cluster_instance" "readers" {
  count                   = var.reader_count
  identifier              = "${var.cluster_identifier}-reader-${count.index + 1}"
  cluster_identifier      = aws_rds_cluster.this.id
  instance_class          = var.instance_class
  engine                  = aws_rds_cluster.this.engine
  engine_version          = aws_rds_cluster.this.engine_version
  db_parameter_group_name = aws_db_parameter_group.this.name
  monitoring_interval     = var.enable_enhanced_monitoring ? var.monitoring_interval : 0
  performance_insights_enabled = var.performance_insights
  publicly_accessible     = false

  apply_immediately = var.apply_immediately

  tags = merge(var.tags, { Role = "reader" })
}

# Optional: custom endpoints (e.g., for read scaling/failover patterns)
# resource "aws_rds_cluster_endpoint" "readers" { ... }
