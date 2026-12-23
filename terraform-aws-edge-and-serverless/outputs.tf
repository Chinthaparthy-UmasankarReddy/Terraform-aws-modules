output "acm_certificate_arn" {
  description = "ARN of the provisioned ACM certificate."
  value       = var.create_acm_certificate ? aws_acm_certificate.this[0].arn : null
}

output "acm_validated_certificate_arn" {
  description = "ARN of the ACM certificate after DNS validation completes."
  value       = length(aws_acm_certificate_validation.this) > 0 ? aws_acm_certificate_validation.this[0].certificate_arn : null
}

output "acm_validation_records" {
  description = "DNS validation CNAME records (useful when DNS is managed outside Route 53)."
  value = var.create_acm_certificate ? [
    for dvo in aws_acm_certificate.this[0].domain_validation_options : {
      domain_name = dvo.domain_name
      name        = dvo.resource_record_name
      type        = dvo.resource_record_type
      value       = dvo.resource_record_value
    }
  ] : []
}

output "lambda_function_arns" {
  description = "Map of Lambda logical keys to function ARNs."
  value = {
    for k, fn in aws_lambda_function.this : k => fn.arn
  }
}

output "lambda_function_names" {
  description = "Map of Lambda logical keys to function names."
  value = {
    for k, fn in aws_lambda_function.this : k => fn.function_name
  }
}

output "lambda_log_group_names" {
  description = "Map of Lambda logical keys to CloudWatch Log Group names."
  value = {
    for k, lg in aws_cloudwatch_log_group.lambda : k => lg.name
  }
}