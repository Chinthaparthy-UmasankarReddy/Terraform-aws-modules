provider "aws" {
  region = var.aws_region
}

module "edge_and_serverless" {
  source = "../.."

  name_prefix                   = var.name_prefix
  create_acm_certificate        = var.create_acm_certificate
  domain_name                   = var.domain_name
  subject_alternative_names     = var.subject_alternative_names
  route53_zone_id               = var.route53_zone_id
  create_dns_validation_records = var.create_dns_validation_records
  kms_key_arn                   = var.kms_key_arn
  lambda_functions              = var.lambda_functions
  tags                          = var.tags
}