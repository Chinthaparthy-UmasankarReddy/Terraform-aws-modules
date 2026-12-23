variable "aws_region" {
  description = "AWS region for the edge and serverless stack."
  type        = string
}

variable "name_prefix" {
  description = "Naming prefix for resources."
  type        = string
}

variable "create_acm_certificate" {
  description = "Create ACM certificate."
  type        = bool
}

variable "domain_name" {
  description = "Primary domain name for ACM."
  type        = string
}

variable "subject_alternative_names" {
  description = "Additional SANs for ACM."
  type        = list(string)
}

variable "route53_zone_id" {
  description = "Route 53 hosted zone ID for DNS validation."
  type        = string
}

variable "create_dns_validation_records" {
  description = "Create Route 53 validation CNAME records."
  type        = bool
}

variable "kms_key_arn" {
  description = "KMS CMK ARN for Lambda env/logs encryption."
  type        = string
}

variable "lambda_functions" {
  description = "Lambda functions map passed to the module."
  type = map(object({
    description            = string
    runtime                = string
    handler                = string
    source_dir             = optional(string)
    artifact_s3_bucket     = optional(string)
    artifact_s3_key        = optional(string)
    artifact_s3_object_ver = optional(string)
    memory_size            = optional(number, 256)
    timeout                = optional(number, 30)
    log_retention_days     = optional(number, 90)
    environment_variables  = optional(map(string), {})
    vpc_subnet_ids         = optional(list(string), [])
    vpc_security_group_ids = optional(list(string), [])
    policy_statements = optional(list(object({
      sid       = string
      effect    = string
      actions   = list(string)
      resources = list(string)
    })), [])
  }))
}

variable "tags" {
  description = "Common tags for edge and serverless resources."
  type        = map(string)
}