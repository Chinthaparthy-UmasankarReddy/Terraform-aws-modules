variable "name" {
  description = "Base name for the VPC and associated network resources."
  type        = string

  validation {
    condition     = length(var.name) >= 2 && length(var.name) <= 48
    error_message = "name must be between 2 and 48 characters."
  }
}

variable "vpc_cidr" {
  description = "Primary IPv4 CIDR block for the VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "az_count" {
  description = "Number of Availability Zones to span (2 or 3 recommended for HA)."
  type        = number
  default     = 3

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 4
    error_message = "az_count must be between 2 and 4."
  }
}

variable "subnet_newbits" {
  description = "CIDR bit increment added to vpc_cidr for each subnet tier (e.g., 4 for /20 from /16, 6 for /22 from /16)."
  type        = number
  default     = 4
}

variable "create_database_subnets" {
  description = "Whether to provision isolated database subnets with no internet or NAT route."
  type        = bool
  default     = true
}

variable "nat_gateway_mode" {
  description = "NAT gateway topology: 'none', 'single' (cost-optimized non-prod), or 'per_az' (HA prod)."
  type        = string
  default     = "per_az"

  validation {
    condition     = contains(["none", "single", "per_az"], var.nat_gateway_mode)
    error_message = "nat_gateway_mode must be one of: none, single, per_az."
  }
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC."
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS resolution in the VPC."
  type        = bool
  default     = true
}

variable "eks_cluster_name" {
  description = "Optional EKS cluster name used to add kubernetes.io/cluster/<name> subnet tags."
  type        = string
  default     = null
}

variable "enable_alb_subnet_tags" {
  description = "Whether to apply AWS Load Balancer Controller discovery tags on public and private subnets."
  type        = bool
  default     = true
}

variable "enable_flow_logs" {
  description = "Whether to enable VPC Flow Logs sent to CloudWatch Logs."
  type        = bool
  default     = true
}

variable "flow_logs_retention_days" {
  description = "CloudWatch Log Group retention period in days for VPC Flow Logs."
  type        = number
  default     = 90

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.flow_logs_retention_days)
    error_message = "flow_logs_retention_days must be a valid CloudWatch Logs retention value."
  }
}

variable "flow_logs_kms_key_arn" {
  description = "KMS key ARN used to encrypt the VPC Flow Logs CloudWatch Log Group (required when enable_flow_logs is true)."
  type        = string
  default     = null
}

variable "flow_logs_traffic_type" {
  description = "Type of VPC Flow Logs traffic to capture (ALL, ACCEPT, or REJECT)."
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ALL", "ACCEPT", "REJECT"], var.flow_logs_traffic_type)
    error_message = "flow_logs_traffic_type must be ALL, ACCEPT, or REJECT."
  }
}

variable "tags" {
  description = "Common tags applied to VPC and child resources."
  type        = map(string)
  default     = {}
}