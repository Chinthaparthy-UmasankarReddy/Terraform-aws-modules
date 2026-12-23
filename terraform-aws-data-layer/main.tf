resource "aws_db_subnet_group" "this" {
  name        = "${var.cluster_identifier}-db-subnets"
  description = "Isolated subnets for ${var.cluster_identifier}"
  subnet_ids  = var.database_subnet_ids

  tags = merge(local.common_tags, {
    Name = "${var.cluster_identifier}-db-subnets"
  })
}

resource "aws_security_group" "aurora" {
  name        = "${var.cluster_identifier}-aurora-sg"
  description = "Restrict PostgreSQL access to approved application security groups"
  vpc_id      = var.vpc_id

  tags = merge(local.common_tags, {
    Name = "${var.cluster_identifier}-aurora-sg"
  })
}

resource "aws_vpc_security_group_ingress_rule" "postgres_from_apps" {
  for_each = toset(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.aurora.id
  referenced_security_group_id = each.value
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
  description                  = "Allow PostgreSQL from ${each.value}"
}

resource "aws_rds_cluster_parameter_group" "this" {
  name        = "${var.cluster_identifier}-pg"
  family      = var.parameter_group_family
  description = "Managed Aurora PostgreSQL parameter group for ${var.cluster_identifier}"

  parameter {
    name  = "rds.force_ssl"
    value = var.force_ssl ? "1" : "0"
  }

  parameter {
    name  = "log_connections"
    value = "1"
  }

  tags = local.common_tags
}

resource "aws_rds_cluster" "this" {
  cluster_identifier                  = var.cluster_identifier
  engine                              = "aurora-postgresql"
  engine_version                      = var.engine_version
  database_name                       = var.database_name
  master_username                     = var.master_username
  manage_master_user_password         = true
  master_user_secret_kms_key_id       = var.kms_key_arn
  db_subnet_group_name                = aws_db_subnet_group.this.name
  vpc_security_group_ids              = [aws_security_group.aurora.id]
  db_cluster_parameter_group_name     = aws_rds_cluster_parameter_group.this.name
  storage_encrypted                   = true
  kms_key_id                          = var.kms_key_arn
  backup_retention_period             = var.backup_retention_period
  deletion_protection                 = var.deletion_protection
  skip_final_snapshot                 = var.skip_final_snapshot
  final_snapshot_identifier           = var.skip_final_snapshot ? null : "${var.cluster_identifier}-final"
  iam_database_authentication_enabled = var.enable_iam_database_authentication
  enabled_cloudwatch_logs_exports     = var.enabled_cloudwatch_logs_exports

  tags = merge(local.common_tags, {
    Name = var.cluster_identifier
  })
}

resource "aws_rds_cluster_instance" "this" {
  count = var.instance_count

  identifier                      = "${var.cluster_identifier}-${count.index + 1}"
  cluster_identifier              = aws_rds_cluster.this.id
  instance_class                  = var.instance_class
  engine                          = aws_rds_cluster.this.engine
  engine_version                  = aws_rds_cluster.this.engine_version
  publicly_accessible             = false
  db_subnet_group_name            = aws_db_subnet_group.this.name
  performance_insights_enabled    = true
  performance_insights_kms_key_id = var.kms_key_arn

  tags = merge(local.common_tags, {
    Name = "${var.cluster_identifier}-${count.index + 1}"
  })
}

resource "aws_secretsmanager_secret" "app_extra" {
  for_each = var.extra_secret_names

  name                    = each.value
  description             = "Application database secret container for ${each.key}"
  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = 30

  tags = merge(local.common_tags, {
    SecretScope = each.key
  })
}