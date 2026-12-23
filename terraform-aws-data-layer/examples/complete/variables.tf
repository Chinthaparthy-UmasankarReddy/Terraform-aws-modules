variable "aws_region" {
  description = "AWS region for the Aurora data layer stack."
  type        = string
}

variable "cluster_identifier" {
  description = "Aurora cluster identifier."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID from vpc-baseline."
  type        = string
}

variable "database_subnet_ids" {
  description = "Isolated database subnet IDs from vpc-baseline."
  type        = list(string)
}

variable "allowed_security_group_ids" {
  description = "Application security group IDs allowed on port 5432."
  type        = list(string)
}

variable "engine_version" {
  description = "Aurora PostgreSQL engine version."
  type        = string
}

variable "parameter_group_family" {
  description = "Aurora PostgreSQL parameter group family."
  type        = string
}

variable "database_name" {
  description = "Initial database name."
  type        = string
}

variable "master_username" {
  description = "Master database username."
  type        = string
}

variable "instance_class" {
  description = "Aurora instance class."
  type        = string
}

variable "instance_count" {
  description = "Number of Aurora instances."
  type        = number
}

variable "kms_key_arn" {
  description = "KMS CMK ARN for Aurora and Secrets Manager encryption."
  type        = string
}

variable "backup_retention_period" {
  description = "Backup retention period in days."
  type        = number
}

variable "deletion_protection" {
  description = "Enable cluster deletion protection."
  type        = bool
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on destroy."
  type        = bool
}

variable "enable_iam_database_authentication" {
  description = "Enable IAM DB authentication."
  type        = bool
}

variable "force_ssl" {
  description = "Require SSL connections."
  type        = bool
}

variable "extra_secret_names" {
  description = "Additional Secrets Manager secret names for app roles."
  type        = map(string)
}

variable "tags" {
  description = "Common tags for the data layer."
  type        = map(string)
}