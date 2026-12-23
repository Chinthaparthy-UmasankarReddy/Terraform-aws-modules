provider "aws" {
  region = var.aws_region
}

module "eks-platform" {
  source = "../.."

  cluster_name                 = var.cluster_name
  kubernetes_version           = var.kubernetes_version
  vpc_id                       = var.vpc_id
  subnet_ids                   = var.subnet_ids
  kms_key_arn                  = var.kms_key_arn
  endpoint_private_access      = var.endpoint_private_access
  endpoint_public_access       = var.endpoint_public_access
  endpoint_public_access_cidrs = var.endpoint_public_access_cidrs
  access_entries               = var.access_entries
  managed_node_groups          = var.managed_node_groups
  pod_identity_associations    = var.pod_identity_associations
  tags                         = var.tags
}