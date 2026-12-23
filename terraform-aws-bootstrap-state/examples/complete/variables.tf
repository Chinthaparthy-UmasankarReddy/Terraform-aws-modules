variable "aws_region" {
  description = "AWS region for the remote state bootstrap stack."
  type        = string
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for Terraform remote state."
  type        = string
}

variable "kms_alias_name" {
  description = "KMS alias name (without alias/ prefix) for encrypting Terraform state."
  type        = string
}

variable "allowed_principal_arns" {
  description = "IAM role/user ARNs allowed to read/write state and lock files."
  type        = list(string)
  default     = []
}

variable "noncurrent_version_expiration_days" {
  description = "Number of days to retain noncurrent state versions."
  type        = number
  default     = 90
}

variable "tags" {
  description = "Common tags applied to bootstrap resources."
  type        = map(string)
  default     = {}
}