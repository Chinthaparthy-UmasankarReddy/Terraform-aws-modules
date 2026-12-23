variable "aws_region" {
  description = "AWS region for the EKS platform stack."
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name."
  type        = string
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from Module 3."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs from Module 3."
  type        = list(string)
}

variable "kms_key_arn" {
  description = "KMS CMK ARN for secrets and log encryption."
  type        = string
}

variable "endpoint_private_access" {
  description = "Enable private API endpoint."
  type        = bool
}

variable "endpoint_public_access" {
  description = "Enable public API endpoint."
  type        = bool
}

variable "endpoint_public_access_cidrs" {
  description = "Allowed CIDRs for public API endpoint."
  type        = list(string)
}

variable "access_entries" {
  description = "EKS Access Entries for CI/CD and platform admins."
  type = map(object({
    principal_arn = string
    policy_arns   = list(string)
  }))
}

variable "managed_node_groups" {
  description = "Managed node group configurations."
  type = map(object({
    instance_types = list(string)
    capacity_type  = optional(string, "ON_DEMAND")
    min_size       = number
    max_size       = number
    desired_size   = number
    disk_size      = optional(number, 50)
    labels         = optional(map(string), {})
  }))
}

variable "pod_identity_associations" {
  description = "Pod Identity associations for controllers and apps."
  type = map(object({
    namespace       = string
    service_account = string
    role_arn        = string
  }))
}

variable "tags" {
  description = "Common tags applied to EKS resources."
  type        = map(string)
}