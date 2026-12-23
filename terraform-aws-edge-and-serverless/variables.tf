variable "create_acm_certificate" {
  description = "Whether to provision an ACM certificate with DNS validation."
  type        = bool
  default     = true
}

variable "domain_name" {
  description = "Primary domain name for the ACM certificate (required when create_acm_certificate is true)."
  type        = string
  default     = null
}

variable "subject_alternative_names" {
  description = "Additional SANs for the ACM certificate."
  type        = list(string)
  default     = []
}

variable "route53_zone_id" {
  description = "Route 53 hosted zone ID used to create ACM DNS validation records."
  type        = string
  default     = null
}

variable "create_dns_validation_records" {
  description = "Whether to create Route 53 CNAME records for ACM validation. Set false if DNS is externally hosted."
  type        = bool
  default     = true
}

variable "acm_validation_ttl" {
  description = "TTL in seconds for ACM DNS validation records."
  type        = number
  default     = 60
}

variable "kms_key_arn" {
  description = "Customer-managed KMS key ARN for Lambda environment variables and CloudWatch log groups."
  type        = string
}

variable "lambda_functions" {
  description = "Map of standardized Lambda functions to deploy."
  type = map(object({
    description              = string
    runtime                  = string
    handler                  = string
    source_dir               = optional(string)
    artifact_s3_bucket       = optional(string)
    artifact_s3_key          = optional(string)
    artifact_s3_object_ver   = optional(string)
    memory_size              = optional(number, 256)
    timeout                  = optional(number, 30)
    log_retention_days       = optional(number, 90)
    environment_variables    = optional(map(string), {})
    vpc_subnet_ids           = optional(list(string), [])
    vpc_security_group_ids   = optional(list(string), [])
    policy_statements = optional(list(object({
      sid       = string
      effect    = string
      actions   = list(string)
      resources = list(string)
    })), [])
  }))
  default = {}

  validation {
    condition = alltrue([
      for _, fn in var.lambda_functions : (
        (fn.source_dir != null && fn.source_dir != "") ||
        (fn.artifact_s3_bucket != null && fn.artifact_s3_key != null)
      )
    ])
    error_message = "Each Lambda entry must supply either source_dir or both artifact_s3_bucket and artifact_s3_key."
  }
}

variable "name_prefix" {
  description = "Prefix applied to Lambda functions, IAM roles, and log groups."
  type        = string
  default     = "platform"
}

variable "tags" {
  description = "Common tags applied to ACM, IAM, Lambda, and CloudWatch resources."
  type        = map(string)
  default     = {}
}