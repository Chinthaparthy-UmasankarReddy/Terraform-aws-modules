output "cluster_id" {
  description = "Aurora cluster identifier."
  value       = aws_rds_cluster.this.id
}

output "cluster_arn" {
  description = "Aurora cluster ARN."
  value       = aws_rds_cluster.this.arn
}

output "cluster_endpoint" {
  description = "Writer endpoint for the Aurora cluster."
  value       = aws_rds_cluster.this.endpoint
}

output "cluster_reader_endpoint" {
  description = "Reader endpoint for the Aurora cluster."
  value       = aws_rds_cluster.this.reader_endpoint
}

output "security_group_id" {
  description = "Security group ID attached to the Aurora cluster."
  value       = aws_security_group.aurora.id
}

output "master_secret_arn" {
  description = "Secrets Manager ARN for the RDS-managed master credentials."
  value       = aws_rds_cluster.this.master_user_secret[0].secret_arn
}

output "extra_secret_arns" {
  description = "Map of extra secret keys to Secrets Manager ARNs."
  value = {
    for k, s in aws_secretsmanager_secret.app_extra : k => s.arn
  }
}