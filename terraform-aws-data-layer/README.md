### `terraform-aws-data-layer/README.md`

```markdown
# terraform-aws-data-layer

Provisions an encrypted Amazon Aurora PostgreSQL cluster in isolated database subnets, RDS-managed master credentials (`manage_master_user_password`), TLS enforcement (`rds.force_ssl`), security group ingress from approved callers, Performance Insights with KMS encryption, and optional Secrets Manager containers.

## Folder Structure

```text
terraform-aws-data-layer/
├── versions.tf
├── variables.tf
├── locals.tf
├── main.tf
├── outputs.tf
└── examples/
    └── complete/
        ├── versions.tf
        ├── variables.tf
        ├── main.tf
        └── terraform.tfvars

```

## Requirements

| Name | Version |
| --- | --- |
| terraform | `>= 1.10.0` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the full wired example (`versions.tf`, `variables.tf`, `main.tf`, and `terraform.tfvars`).

```hcl
module "data_layer" {
  source = "../../"

  cluster_identifier                 = var.cluster_identifier
  vpc_id                             = var.vpc_id
  database_subnet_ids                = var.database_subnet_ids
  allowed_security_group_ids         = var.allowed_security_group_ids
  engine_version                     = var.engine_version
  parameter_group_family             = var.parameter_group_family
  database_name                      = var.database_name
  master_username                    = var.master_username
  instance_class                     = var.instance_class
  instance_count                     = var.instance_count
  kms_key_arn                        = var.kms_key_arn
  backup_retention_period            = var.backup_retention_period
  deletion_protection                = var.deletion_protection
  skip_final_snapshot                = var.skip_final_snapshot
  enable_iam_database_authentication = var.enable_iam_database_authentication
  force_ssl                          = var.force_ssl
  extra_secret_names                 = var.extra_secret_names
  tags                               = var.tags
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `cluster_identifier` | Unique identifier for the Aurora PostgreSQL cluster | `string` | n/a | yes |
| `vpc_id` | VPC ID where the Aurora security group and DB subnet group live | `string` | n/a | yes |
| `database_subnet_ids` | List of isolated database subnet IDs across at least 2 AZs | `list(string)` | n/a | yes |
| `kms_key_arn` | Customer-managed KMS key ARN for storage, backups, Performance Insights, and Secrets Manager | `string` | n/a | yes |
| `allowed_security_group_ids` | Security group IDs allowed to connect to PostgreSQL on port `5432` | `list(string)` | `[]` | no |
| `engine_version` | Aurora PostgreSQL engine version | `string` | `"16.6"` | no |
| `parameter_group_family` | DB cluster parameter group family matching the PostgreSQL major version | `string` | `"aurora-postgresql16"` | no |
| `database_name` | Initial database name created inside the cluster | `string` | `"appdb"` | no |
| `master_username` | Master database username | `string` | `"dbadmin"` | no |
| `instance_class` | Instance class for Aurora writer/reader nodes | `string` | `"db.r6g.large"` | no |
| `instance_count` | Number of Aurora cluster instances (`1`–`15`) | `number` | `2` | no |
| `backup_retention_period` | Automated backup retention in days (`1`–`35`) | `number` | `14` | no |
| `deletion_protection` | Prevent accidental deletion of the Aurora cluster | `bool` | `true` | no |
| `skip_final_snapshot` | Skip creating a final snapshot on destroy | `bool` | `false` | no |
| `enable_iam_database_authentication` | Enable IAM database authentication for short-lived token connections | `bool` | `true` | no |
| `force_ssl` | Require TLS/SSL for connections via `rds.force_ssl` | `bool` | `true` | no |
| `enabled_cloudwatch_logs_exports` | Log types to export to CloudWatch Logs | `list(string)` | `["postgresql"]` | no |
| `extra_secret_names` | Optional map of additional application-scoped Secrets Manager entries | `map(string)` | `{}` | no |
| `tags` | Common tags applied to Aurora and Secrets Manager resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `cluster_id` | Aurora cluster identifier |
| `cluster_arn` | Aurora cluster ARN |
| `cluster_endpoint` | Writer endpoint for the Aurora cluster |
| `cluster_reader_endpoint` | Reader endpoint for the Aurora cluster |
| `security_group_id` | Security group ID attached to the Aurora cluster |
| `master_secret_arn` | Secrets Manager ARN for the RDS-managed master credentials |
| `extra_secret_arns` | Map of extra secret keys to Secrets Manager ARNs |

## Operational & Security Notes

* **KMS permissions:** Grant `rds.amazonaws.com` and `secretsmanager.amazonaws.com` encryption/decryption permissions in the KMS key policy before applying.
* **Application secrets:** `extra_secret_names` provisions secret containers only; populate credentials out-of-band or via External Secrets Operator.
* **Cleanup:** Remove `terraform.tfstate`, `terraform.tfstate.backup`, and `tfplan` files from `examples/complete/` before committing or tagging.

```
