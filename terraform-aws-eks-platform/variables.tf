variable "cluster_name" {
  description = "Name of the Amazon EKS cluster."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-_]{1,99}$", var.cluster_name))
    error_message = "cluster_name must be 2-100 characters starting with a letter."
  }
}

variable "kubernetes_version" {
  description = "Target Kubernetes control plane version."
  type        = string
  default     = "1.33"
}

variable "vpc_id" {
  description = "VPC ID where the EKS cluster and node groups are deployed."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for EKS managed node groups and control-plane ENIs."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Provide at least 2 private subnet IDs for EKS high availability."
  }
}

variable "kms_key_arn" {
  description = "Customer-managed KMS key ARN for EKS envelope encryption and control-plane logs."
  type        = string
}

variable "endpoint_private_access" {
  description = "Enable private API server endpoint access from inside the VPC."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Enable public API server endpoint access (restrict with CIDRs in production)."
  type        = bool
  default     = false
}

variable "endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public EKS API endpoint when enabled."
  type        = list(string)
  default     = []
}

variable "enabled_log_types" {
  description = "EKS control plane log types exported to CloudWatch Logs."
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "access_entries" {
  description = "EKS Access Entries map (IAM principal ARN -> access policies) for CI/CD and operators."
  type = map(object({
    principal_arn = string
    policy_arns   = list(string)
  }))
  default = {}
}

variable "managed_node_groups" {
  description = "Map of EKS managed node groups."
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
  description = "Map of Pod Identity associations linking Kubernetes ServiceAccounts to IAM roles."
  type = map(object({
    namespace       = string
    service_account = string
    role_arn        = string
  }))
  default = {}
}

variable "eks_module_version" {
  description = "Version constraint for upstream terraform-aws-modules/eks/aws."
  type        = string
  default     = "~> 21.0"
}

variable "tags" {
  description = "Common tags applied to EKS cluster, IAM roles, and add-ons."
  type        = map(string)
  default     = {}
}