provider "aws" {
  region = var.aws_region
}

module "vpc_baseline" {
  source = "../.."

  name                     = var.vpc_name
  vpc_cidr                 = var.vpc_cidr
  az_count                 = var.az_count
  subnet_newbits           = var.subnet_newbits
  create_database_subnets  = var.create_database_subnets
  nat_gateway_mode         = var.nat_gateway_mode
  eks_cluster_name         = var.eks_cluster_name
  enable_alb_subnet_tags   = var.enable_alb_subnet_tags
  enable_flow_logs         = var.enable_flow_logs
  flow_logs_retention_days = var.flow_logs_retention_days
  flow_logs_kms_key_arn    = var.flow_logs_kms_key_arn
  flow_logs_traffic_type   = var.flow_logs_traffic_type
  tags                     = var.tags
}