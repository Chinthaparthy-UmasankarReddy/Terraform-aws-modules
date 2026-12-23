variable "create_oidc_provider" {
  description = "Whether to create the GitHub Actions OIDC provider in this account. Set to false if one already exists."
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "ARN of an existing GitHub Actions OIDC provider when create_oidc_provider is false."
  type        = string
  default     = null
}

variable "oidc_client_id_list" {
  description = "Audience values accepted by the OIDC provider."
  type        = list(string)
  default     = ["sts.amazonaws.com"]
}

variable "oidc_thumbprint_list" {
  description = "Legacy SHA-1 thumbprint list for the OIDC provider (AWS validates GitHub OIDC tokens without thumbprints, but provider schemas may still accept/require it)."
  type        = list(string)
  default     = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

variable "permission_boundary_arn" {
  description = "Optional IAM permission boundary ARN attached to created CI/CD roles (Checkov/SCP defense-in-depth)."
  type        = string
  default     = null
}

variable "terraform_state_bucket_arn" {
  description = "ARN of the S3 bucket storing Terraform remote state."
  type        = string
}

variable "terraform_state_kms_key_arn" {
  description = "ARN of the KMS key encrypting the Terraform remote state bucket."
  type        = string
}

variable "terraform_roles" {
  description = "Map of Terraform CI/CD roles to provision. Keys are logical role names (e.g., plan-dev, apply-prod)."
  type = map(object({
    description              = string
    subject_claims           = list(string) # e.g., ["repo:org/repo:environment:prod"] or immutable "repo:org@123/repo@456:ref:refs/heads/main"
    max_session_duration     = optional(number, 3600)
    allow_state_write        = optional(bool, false)
    state_key_prefixes       = optional(list(string), ["*"])
    read_only_policy_arns    = optional(list(string), [])
    custom_policy_jsons      = optional(map(string), {})
    enable_sts_caller_check  = optional(bool, true)
  }))

  validation {
    condition = alltrue([
      for _, r in var.terraform_roles : length(r.subject_claims) > 0
    ])
    error_message = "Every role in terraform_roles must specify at least one explicit OIDC subject_claims entry."
  }

  validation {
    condition = alltrue([
      for _, r in var.terraform_roles : r.max_session_duration >= 900 && r.max_session_duration <= 43200
    ])
    error_message = "max_session_duration must be between 900 and 43200 seconds."
  }
}

variable "name_prefix" {
  description = "Prefix applied to IAM role and policy names."
  type        = string
  default     = "tf-cicd"
}

variable "tags" {
  description = "Common tags applied to taggable resources."
  type        = map(string)
  default     = {}
}