provider "aws" {
  region = var.aws_region
}

module "data_layer" {
  source = "../.."

  cluster_identifier                 = var.cluster_identifier
  vpc_id                             = var.vpc_id
  database_subnet_ids                = var.database_subnet_ids
  allowed_security_group_ids         = var.allowed_security_group_ids
  engine_version                     = var.engine_version
  parameter_group_family             = var.parameter_group_family
  database_name                      = var.database_name
  master_username                    = var.master_username
  instance_class                     = var.instance_class
  instance_count                     = var.instance_count
  kms_key_arn                        = var.kms_key_arn
  backup_retention_period            = var.backup_retention_period
  deletion_protection                = var.deletion_protection
  skip_final_snapshot                = var.skip_final_snapshot
  enable_iam_database_authentication = var.enable_iam_database_authentication
  force_ssl                          = var.force_ssl
  extra_secret_names                 = var.extra_secret_names
  tags                               = var.tags
}