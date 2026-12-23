variable "aws_region" {
  description = "AWS region for the IAM OIDC baseline stack."
  type        = string
}

variable "create_oidc_provider" {
  description = "Whether to create the GitHub Actions OIDC provider."
  type        = bool
  default     = true
}

variable "oidc_provider_arn" {
  description = "Existing OIDC provider ARN when create_oidc_provider is false."
  type        = string
  default     = null
}

variable "permission_boundary_arn" {
  description = "Optional IAM permission boundary ARN attached to CI/CD roles."
  type        = string
  default     = null
}

variable "terraform_state_bucket_arn" {
  description = "ARN of the S3 bucket holding Terraform remote state."
  type        = string
}

variable "terraform_state_kms_key_arn" {
  description = "ARN of the KMS key encrypting Terraform remote state."
  type        = string
}

variable "plan_repo_subjects" {
  description = "OIDC subject claims allowed for the read-only plan role."
  type        = list(string)
}

variable "apply_vpc_subjects" {
  description = "OIDC subject claims allowed for the VPC apply role."
  type        = list(string)
}

variable "vpc_manage_actions" {
  description = "Scoped EC2/Logs actions granted to the VPC Terraform apply role."
  type        = list(string)
}

variable "tags" {
  description = "Common tags applied to IAM resources."
  type        = map(string)
  default     = {}
}