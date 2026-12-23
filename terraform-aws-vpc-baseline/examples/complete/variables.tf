variable "aws_region" {
  description = "AWS region for the VPC baseline stack."
  type        = string
}

variable "vpc_name" {
  description = "Name of the VPC."
  type        = string
}

variable "vpc_cidr" {
  description = "Primary IPv4 CIDR block for the VPC."
  type        = string
}

variable "az_count" {
  description = "Number of Availability Zones."
  type        = number
}

variable "subnet_newbits" {
  description = "CIDR increment for subnet tiers."
  type        = number
}

variable "create_database_subnets" {
  description = "Create isolated database subnets."
  type        = bool
}

variable "nat_gateway_mode" {
  description = "NAT gateway topology (none, single, per_az)."
  type        = string
}

variable "eks_cluster_name" {
  description = "EKS cluster name for subnet tagging."
  type        = string
}

variable "enable_alb_subnet_tags" {
  description = "Enable AWS Load Balancer Controller subnet tags."
  type        = bool
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs."
  type        = bool
}

variable "flow_logs_retention_days" {
  description = "Retention period in days for VPC Flow Logs."
  type        = number
}

variable "flow_logs_kms_key_arn" {
  description = "KMS key ARN for encrypting VPC Flow Logs."
  type        = string
}

variable "flow_logs_traffic_type" {
  description = "Traffic type captured by VPC Flow Logs."
  type        = string
}

variable "tags" {
  description = "Common tags applied to VPC resources."
  type        = map(string)
}