############################
# Example: VPC pieces assumed existing & passed in
############################

# Example secret for DB master password (or reference an existing secret)
resource "random_password" "db_master" {
  length  = 24
  special = true
}

resource "aws_secretsmanager_secret" "db_master_secret" {
  name        = "${var.cluster_identifier}-master-password"
  description = "Master password for ${var.cluster_identifier}"
}

resource "aws_secretsmanager_secret_version" "db_master_secret_value" {
  secret_id     = aws_secretsmanager_secret.db_master_secret.id
  secret_string = random_password.db_master.result
}

############################
# Security Group for Aurora
############################

resource "aws_security_group" "aurora_db" {
  name        = "${var.cluster_identifier}-sg"
  description = "Aurora Babelfish security group"
  vpc_id      = var.vpc_id

  # Allow Postgres (5432) and TDS (1433) from DMS
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.dms_security_group_id]
    description     = "Postgres from DMS"
  }

  ingress {
    from_port       = 1433
    to_port         = 1433
    protocol        = "tcp"
    security_groups = [var.dms_security_group_id]
    description     = "TDS from DMS"
  }

  # Optional: admin/bastion access
  dynamic "ingress" {
    for_each = var.allow_admin_cidrs
    content {
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
      description = "Admin Postgres"
    }
  }

  dynamic "ingress" {
    for_each = var.allow_admin_cidrs
    content {
      from_port   = 1433
      to_port     = 1433
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
      description = "Admin TDS"
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project = "data-migration"
    Env     = "dev"
  }
}

############################
# Call the reusable module
############################

module "aurora_babelfish" {
  source = "../../modules/aurora-babelfish"

  cluster_identifier    = var.cluster_identifier
  vpc_id                = var.vpc_id
  private_subnet_ids    = var.private_subnet_ids
  db_security_group_ids = [aws_security_group.aurora_db.id]

  kms_key_id      = var.kms_key_id
  db_name         = var.db_name
  master_username = var.db_admin_username

  # Read the master password from Secrets Manager at apply-time
  master_password_secret_arn = aws_secretsmanager_secret.db_master_secret.arn

  engine_version                 = var.engine_version
  instance_class                 = var.instance_class
  reader_count                   = var.reader_count
  backup_retention_days          = var.backup_retention_days
  performance_insights           = var.performance_insights
  enable_enhanced_monitoring     = var.enable_enhanced_monitoring
  monitoring_interval            = var.monitoring_interval

  # Babelfish & SSL related toggles/ports
  tds_port     = 1433
  force_ssl    = true
  pg_port      = 5432
  apply_immediately = true

  tags = {
    Project = "data-migration"
    Env     = "dev"
  }
}

output "aurora_writer_endpoint" {
  value = module.aurora_babelfish.writer_endpoint
}

output "aurora_reader_endpoint" {
  value = module.aurora_babelfish.reader_endpoint
}

output "aurora_tds_port" {
  value = 1433
}
