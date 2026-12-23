locals {
  common_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "edge-and-serverless"
    },
    var.tags
  )

  packaged_lambdas = {
    for k, fn in var.lambda_functions : k => fn
    if fn.source_dir != null && fn.source_dir != ""
  }

  vpc_enabled_lambdas = {
    for k, fn in var.lambda_functions : k => fn
    if length(fn.vpc_subnet_ids) > 0 && length(fn.vpc_security_group_ids) > 0
  }

  # Flatten ACM domain validation options for Route 53 for_each
  acm_validation_records = var.create_acm_certificate && var.create_dns_validation_records && var.route53_zone_id != null ? {
    for dvo in aws_acm_certificate.this[0].domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  } : {}
}