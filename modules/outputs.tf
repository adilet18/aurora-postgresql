output "cluster_arn" {
  value = aws_rds_cluster.this.arn
}

output "cluster_id" {
  value = aws_rds_cluster.this.id
}

output "writer_endpoint" {
  value = aws_rds_cluster.this.endpoint
}

output "reader_endpoint" {
  value = aws_rds_cluster.this.reader_endpoint
}

output "pg_port" {
  value = var.pg_port
}

output "tds_port" {
  value = var.tds_port
}

output "cluster_parameter_group" {
  value = aws_rds_cluster_parameter_group.this.name
}

output "db_parameter_group" {
  value = aws_db_parameter_group.this.name
}
