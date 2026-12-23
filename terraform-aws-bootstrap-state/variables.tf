variable "bucket_name" {
  description = "Globally unique name for the Terraform remote state S3 bucket."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "bucket_name must be 3-63 characters, lowercase alphanumeric, dots, or hyphens."
  }
}

variable "kms_alias_name" {
  description = "Alias name for the KMS key (without 'alias/' prefix)."
  type        = string
  default     = "terraform-state-key"
}

variable "allowed_principal_arns" {
  description = "IAM role/user ARNs permitted to read/write Terraform state and use the KMS key."
  type        = list(string)
  default     = []
}

variable "noncurrent_version_expiration_days" {
  description = "Days to retain noncurrent state file versions before expiration."
  type        = number
  default     = 90

  validation {
    condition     = var.noncurrent_version_expiration_days >= 30
    error_message = "Retain old state versions for at least 30 days for safe rollback."
  }
}

variable "tags" {
  description = "Common tags applied to all resources."
  type        = map(string)
  default     = {}
}