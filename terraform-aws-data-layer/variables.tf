variable "cluster_identifier" {
  description = "Unique identifier for the Aurora PostgreSQL cluster."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,60}$", var.cluster_identifier))
    error_message = "cluster_identifier must start with a letter and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "vpc_id" {
  description = "VPC ID where the Aurora security group and DB subnet group live."
  type        = string
}

variable "database_subnet_ids" {
  description = "List of isolated database subnet IDs across at least 2 AZs."
  type        = list(string)

  validation {
    condition     = length(var.database_subnet_ids) >= 2
    error_message = "Provide at least 2 database subnet IDs for Aurora HA."
  }
}

variable "allowed_security_group_ids" {
  description = "Security group IDs allowed to connect to PostgreSQL on port 5432."
  type        = list(string)
  default     = []
}

variable "engine_version" {
  description = "Aurora PostgreSQL engine version."
  type        = string
  default     = "16.6"
}

variable "parameter_group_family" {
  description = "DB cluster parameter group family matching the PostgreSQL major version."
  type        = string
  default     = "aurora-postgresql16"
}

variable "database_name" {
  description = "Initial database name created inside the cluster."
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "Master database username."
  type        = string
  default     = "dbadmin"
}

variable "instance_class" {
  description = "Instance class for Aurora writer/reader nodes."
  type        = string
  default     = "db.r6g.large"
}

variable "instance_count" {
  description = "Number of Aurora cluster instances (1 for dev, 2+ for HA reader failover)."
  type        = number
  default     = 2

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 15
    error_message = "instance_count must be between 1 and 15."
  }
}

variable "kms_key_arn" {
  description = "Customer-managed KMS key ARN for storage, backup, and Secrets Manager encryption."
  type        = string
}

variable "backup_retention_period" {
  description = "Automated backup retention in days."
  type        = number
  default     = 14

  validation {
    condition     = var.backup_retention_period >= 1 && var.backup_retention_period <= 35
    error_message = "backup_retention_period must be between 1 and 35."
  }
}

variable "deletion_protection" {
  description = "Prevent accidental deletion of the Aurora cluster."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip creating a final snapshot on destroy (set false for production)."
  type        = bool
  default     = false
}

variable "enable_iam_database_authentication" {
  description = "Enable IAM database authentication for short-lived token connections."
  type        = bool
  default     = true
}

variable "force_ssl" {
  description = "Require TLS/SSL for connections via rds.force_ssl."
  type        = bool
  default     = true
}

variable "enabled_cloudwatch_logs_exports" {
  description = "Log types to export to CloudWatch Logs."
  type        = list(string)
  default     = ["postgresql"]
}

variable "extra_secret_names" {
  description = "Optional map of additional application-scoped Secrets Manager entries to provision."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Common tags applied to Aurora and Secrets Manager resources."
  type        = map(string)
  default     = {}
}