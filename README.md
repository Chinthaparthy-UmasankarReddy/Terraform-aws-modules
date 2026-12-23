Here are ready-to-commit `README.md` files for all six modules listed in your prompt—covering requirements, inputs/outputs, `examples/complete` usage with `terraform.tfvars`, and operational/security notes matched to the implementations in this thread.

---

### 1. `terraform-aws-bootstrap-state/README.md`

```markdown
# terraform-aws-bootstrap-state

Provisions a KMS customer-managed key (CMK) and a hardened, versioned S3 bucket for Terraform remote state using **S3-native lockfiles (`use_lockfile = true`)** on Terraform 1.10+.

## Requirements

| Name | Version |
| :--- | :--- |
| terraform | `>= 1.10.0` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the full wired example (`versions.tf`, `variables.tf`, `main.tf`, `terraform.tfvars`, and `backend.tf.example`).

```hcl
module "tf_state" {
  source = "./terraform-aws-bootstrap-state"

  bucket_name                        = "myorg-prod-terraform-state-ap-south-1"
  kms_alias_name                     = "myorg-terraform-state"
  noncurrent_version_expiration_days = 90

  tags = {
    Environment = "shared"
    Owner       = "platform-devops"
  }
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `bucket_name` | Globally unique name for the Terraform remote state S3 bucket | `string` | n/a | yes |
| `kms_alias_name` | Alias name for the KMS key (without `alias/` prefix) | `string` | `"terraform-state-key"` | no |
| `allowed_principal_arns` | IAM role/user ARNs permitted to read/write state and `.tflock` files | `list(string)` | `[]` | no |
| `noncurrent_version_expiration_days` | Days to retain noncurrent state versions (minimum `30`) | `number` | `90` | no |
| `tags` | Common tags applied to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `state_bucket_name` | Name of the S3 remote state bucket |
| `state_bucket_arn` | ARN of the S3 remote state bucket |
| `kms_key_arn` | ARN of the KMS key encrypting remote state |

## Operational Notes

* **Bootstrap migration:** Apply `examples/complete` with local state first, rename `backend.tf.example` to `backend.tf`, and run `terraform init -migrate-state`.
* **Bucket policy guard:** When `allowed_principal_arns` is non-empty, `.tflock` object deletion is scoped strictly to `*.tflock` keys.

```

---

### 2. `terraform-aws-iam-oidc-baseline/README.md`

```markdown
# terraform-aws-iam-oidc-baseline

Configures the GitHub Actions OIDC provider (or reuses an existing one) and provisions least-privilege Terraform CI/CD execution roles with optional permission boundaries and scoped S3/KMS state access.

## Requirements

| Name | Version |
| :--- | :--- |
| terraform | `>= 1.10.0` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the `terraform.tfvars`-driven setup.

```hcl
module "iam_oidc_baseline" {
  source = "./terraform-aws-iam-oidc-baseline"

  create_oidc_provider        = true
  terraform_state_bucket_arn  = "arn:aws:s3:::myorg-prod-terraform-state-ap-south-1"
  terraform_state_kms_key_arn = "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

  terraform_roles = {
    plan-platform = {
      description           = "Read-only Terraform plan role for PR checks"
      subject_claims        = ["repo:myorg/infra-platform:pull_request"]
      allow_state_write     = false
      state_key_prefixes    = ["platform/*.tfstate"]
      read_only_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
    }
  }
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `terraform_state_bucket_arn` | ARN of the S3 bucket storing Terraform remote state | `string` | n/a | yes |
| `terraform_state_kms_key_arn` | ARN of the KMS key encrypting remote state | `string` | n/a | yes |
| `terraform_roles` | Map of CI/CD roles, OIDC `subject_claims`, state permissions, and policies | `map(object(...))` | n/a | yes |
| `create_oidc_provider` | Whether to create the GitHub Actions OIDC provider | `bool` | `true` | no |
| `oidc_provider_arn` | Existing OIDC provider ARN when `create_oidc_provider` is `false` | `string` | `null` | no |
| `oidc_client_id_list` | Audience values accepted by the OIDC provider | `list(string)` | `["sts.amazonaws.com"]` | no |
| `oidc_thumbprint_list` | Legacy SHA-1 thumbprint list for the OIDC provider | `list(string)` | `["6938fd4d98bab03faadb97b34396831e3780aea1"]` | no |
| `permission_boundary_arn` | Optional IAM permission boundary ARN attached to created roles | `string` | `null` | no |
| `name_prefix` | Prefix applied to IAM role and policy names | `string` | `"tf-cicd"` | no |
| `tags` | Common tags applied to taggable resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `oidc_provider_arn` | ARN of the GitHub Actions OIDC provider |
| `role_arns` | Map of role keys to IAM Role ARNs |
| `role_names` | Map of role keys to IAM Role names |

## Operational Notes

* **Existing OIDC provider (`409` conflicts):** Set `create_oidc_provider = false` and pass `oidc_provider_arn`, or import an existing provider into state instead of recreating it.
* **Subject claims:** Bind `apply` roles to protected GitHub environments and verify immutable vs. classic `sub` claims for newer/renamed repositories.

```

---

### 3. `terraform-aws-vpc-baseline/README.md`

```markdown
# terraform-aws-vpc-baseline

Provisions a multi-AZ VPC with deterministic `cidrsubnet`-allocated public, private, and isolated database subnets, configurable NAT gateways (`none`, `single`, `per_az`), EKS/ALB discovery tags, and KMS-encrypted CloudWatch VPC Flow Logs.

## Requirements

| Name | Version |
| :--- | :--- |
| terraform | `>= 1.10.0` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the full wired example (`variables.tf`, `main.tf`, `terraform.tfvars`).

```hcl
module "vpc_baseline" {
  source = "./terraform-aws-vpc-baseline"

  name                    = "uma-devsecops-vpc"
  vpc_cidr                = "10.20.0.0/16"
  az_count                = 3
  nat_gateway_mode        = "per_az"
  eks_cluster_name        = "uma-devsecops-eks"
  flow_logs_kms_key_arn   = "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `name` | Base name for the VPC and network resources | `string` | n/a | yes |
| `vpc_cidr` | Primary IPv4 CIDR block for the VPC | `string` | n/a | yes |
| `az_count` | Number of Availability Zones (`2`–`4`) | `number` | `3` | no |
| `subnet_newbits` | CIDR bit increment per subnet tier | `number` | `4` | no |
| `create_database_subnets` | Whether to create isolated database subnets | `bool` | `true` | no |
| `nat_gateway_mode` | `none`, `single`, or `per_az` | `string` | `"per_az"` | no |
| `eks_cluster_name` | Optional EKS cluster name for `kubernetes.io/cluster/<name>` tags | `string` | `null` | no |
| `enable_alb_subnet_tags` | Apply AWS Load Balancer Controller discovery tags | `bool` | `true` | no |
| `enable_flow_logs` | Enable CloudWatch VPC Flow Logs | `bool` | `true` | no |
| `flow_logs_retention_days` | CloudWatch Log Group retention in days | `number` | `90` | no |
| `flow_logs_kms_key_arn` | KMS CMK ARN required when `enable_flow_logs` is `true` | `string` | `null` | no |
| `flow_logs_traffic_type` | `ALL`, `ACCEPT`, or `REJECT` | `string` | `"ALL"` | no |
| `tags` | Common tags applied to VPC and child resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `vpc_id` | ID of the VPC |
| `vpc_cidr_block` | Primary IPv4 CIDR block |
| `public_subnet_ids` | Map of AZ to public subnet ID |
| `private_subnet_ids` | Map of AZ to private subnet ID |
| `database_subnet_ids` | Map of AZ to isolated database subnet ID |
| `private_route_table_ids` | Map of AZ to private route table ID |
| `nat_gateway_ids` | Map of AZ to NAT Gateway ID |
| `flow_logs_log_group_name` | CloudWatch Log Group name for VPC Flow Logs |

## Operational Notes

* **KMS policy for CloudWatch Logs:** Ensure `flow_logs_kms_key_arn` permits `logs.<region>.amazonaws.com` to encrypt/decrypt log groups in the target region.

```

---

### 4. `terraform-aws-data-layer/README.md`

```markdown
# terraform-aws-data-layer

Provisions an encrypted Aurora PostgreSQL cluster in isolated database subnets, RDS-managed master credentials (`manage_master_user_password`), TLS enforcement (`rds.force_ssl`), security group ingress from approved callers, and optional Secrets Manager containers.

## Requirements

| Name | Version |
| :--- | :--- |
| terraform | `>= 1.10.0` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the `terraform.tfvars`-driven setup.

```hcl
module "data_layer" {
  source = "./terraform-aws-data-layer"

  cluster_identifier  = "uma-devsecops-aurora-pg"
  vpc_id              = "vpc-0123456789abcdef0"
  database_subnet_ids = ["subnet-db-1a", "subnet-db-1b", "subnet-db-1c"]
  kms_key_arn         = "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `cluster_identifier` | Unique Aurora PostgreSQL cluster identifier | `string` | n/a | yes |
| `vpc_id` | VPC ID for DB subnet group and security group | `string` | n/a | yes |
| `database_subnet_ids` | Isolated DB subnet IDs across at least 2 AZs | `list(string)` | n/a | yes |
| `kms_key_arn` | KMS CMK ARN for storage, backups, Performance Insights, and Secrets Manager | `string` | n/a | yes |
| `allowed_security_group_ids` | Security group IDs allowed to reach port `5432` | `list(string)` | `[]` | no |
| `engine_version` | Aurora PostgreSQL engine version | `string` | `"16.6"` | no |
| `parameter_group_family` | DB cluster parameter group family | `string` | `"aurora-postgresql16"` | no |
| `database_name` | Initial database name | `string` | `"appdb"` | no |
| `master_username` | Master database username | `string` | `"dbadmin"` | no |
| `instance_class` | Aurora instance class | `string` | `"db.r6g.large"` | no |
| `instance_count` | Number of cluster instances (`1`–`15`) | `number` | `2` | no |
| `backup_retention_period` | Automated backup retention in days (`1`–`35`) | `number` | `14` | no |
| `deletion_protection` | Prevent accidental cluster deletion | `bool` | `true` | no |
| `skip_final_snapshot` | Skip final snapshot on destroy | `bool` | `false` | no |
| `enable_iam_database_authentication` | Enable IAM DB token authentication | `bool` | `true` | no |
| `force_ssl` | Set `rds.force_ssl` to require TLS connections | `bool` | `true` | no |
| `enabled_cloudwatch_logs_exports` | Log types exported to CloudWatch Logs | `list(string)` | `["postgresql"]` | no |
| `extra_secret_names` | Map of additional Secrets Manager entries for apps | `map(string)` | `{}` | no |
| `tags` | Common tags applied to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `cluster_id` | Aurora cluster identifier |
| `cluster_arn` | Aurora cluster ARN |
| `cluster_endpoint` | Writer endpoint |
| `cluster_reader_endpoint` | Reader endpoint |
| `security_group_id` | Security group ID attached to the cluster |
| `master_secret_arn` | Secrets Manager ARN for RDS-managed master credentials |
| `extra_secret_arns` | Map of extra secret keys to Secrets Manager ARNs |

## Operational Notes

* **Secrets population:** `extra_secret_names` creates containers only; populate application credentials via rotation pipelines or External Secrets Operator.
* **KMS permissions:** Grant `rds.amazonaws.com` and `secretsmanager.amazonaws.com` access in the KMS key policy before applying.

```

---

### 5. `terraform-aws-eks-platform/README.md`

```markdown
# terraform-aws-eks-platform

Wraps `terraform-aws-modules/eks/aws` with KMS envelope encryption, CloudWatch control-plane logging, explicit EKS Access Entries, IRSA enabled, core add-ons (`coredns`, `eks-pod-identity-agent`, `kube-proxy`, `vpc-cni`), GP3 encrypted managed node groups, and Pod Identity associations.

## Requirements

| Name | Version |
| :--- | :--- |
| terraform | `>= 1.10.0` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the `terraform.tfvars`-driven setup.

```hcl
module "eks_platform" {
  source = "./terraform-aws-eks-platform"

  cluster_name = "uma-devsecops-eks"
  vpc_id       = "vpc-0123456789abcdef0"
  subnet_ids   = ["subnet-priv-1a", "subnet-priv-1b", "subnet-priv-1c"]
  kms_key_arn  = "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

  managed_node_groups = {
    core = {
      instance_types = ["m6i.large"]
      min_size       = 2
      max_size       = 6
      desired_size   = 3
    }
  }
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `cluster_name` | Name of the Amazon EKS cluster | `string` | n/a | yes |
| `vpc_id` | VPC ID for cluster and node groups | `string` | n/a | yes |
| `subnet_ids` | Private subnet IDs (at least 2 for HA) | `list(string)` | n/a | yes |
| `kms_key_arn` | KMS CMK ARN for secrets encryption, logs, and EBS | `string` | n/a | yes |
| `managed_node_groups` | Map of EKS managed node group configurations | `map(object(...))` | n/a | yes |
| `kubernetes_version` | Control plane Kubernetes version | `string` | `"1.33"` | no |
| `endpoint_private_access` | Enable private API endpoint | `bool` | `true` | no |
| `endpoint_public_access` | Enable public API endpoint | `bool` | `false` | no |
| `endpoint_public_access_cidrs` | Allowed CIDRs for public API access | `list(string)` | `[]` | no |
| `enabled_log_types` | Control-plane log types sent to CloudWatch | `list(string)` | `["api", "audit", "authenticator", "controllerManager", "scheduler"]` | no |
| `access_entries` | Map of IAM principals to cluster access policies | `map(object(...))` | `{}` | no |
| `pod_identity_associations` | Map of namespace/service-account to IAM role associations | `map(object(...))` | `{}` | no |
| `eks_module_version` | Version constraint for `terraform-aws-modules/eks/aws` | `string` | `"~> 21.0"` | no |
| `tags` | Common tags applied to cluster and add-ons | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `cluster_name` | Name of the EKS cluster |
| `cluster_arn` | ARN of the EKS cluster |
| `cluster_endpoint` | Kubernetes API server endpoint URL |
| `cluster_certificate_authority_data` | Base64-encoded CA certificate (sensitive) |
| `node_security_group_id` | Worker node security group ID (for Module 4 DB ingress) |
| `oidc_provider_arn` | OIDC provider ARN for IRSA |
| `pod_identity_association_ids` | Map of Pod Identity association IDs |

## Operational Notes

* **Cluster creator admin permissions:** Disabled by default (`enable_cluster_creator_admin_permissions = false`); supply explicit `access_entries` for CI/CD and platform admins.

```

---

### 6. `terraform-aws-edge-and-serverless/README.md`

```markdown
# terraform-aws-edge-and-serverless

Provisions DNS-validated ACM certificates (with optional Route 53 validation records) and standardized AWS Lambda functions using `archive_file` zip packaging or pre-built S3 artifacts, KMS-encrypted CloudWatch log groups, X-Ray active tracing, least-privilege IAM policies, and optional VPC attachment.

## Requirements

| Name | Version |
| :--- | :--- |
| terraform | `>= 1.10.0` |
| archive | `~> 2.7` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the `terraform.tfvars`-driven setup.

```hcl
module "edge_and_serverless" {
  source = "./terraform-aws-edge-and-serverless"

  name_prefix     = "uma-devsecops"
  domain_name     = "api.example.internal"
  route53_zone_id = "Z0123456789ABCDEF"
  kms_key_arn     = "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

  lambda_functions = {
    log-hygiene = {
      description = "Prunes stale artifacts"
      runtime     = "python3.12"
      handler     = "handler.lambda_handler"
      source_dir  = "./src/log-hygiene"
    }
  }
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `kms_key_arn` | KMS CMK ARN for Lambda env vars and CloudWatch log groups | `string` | n/a | yes |
| `create_acm_certificate` | Whether to provision an ACM certificate | `bool` | `true` | no |
| `domain_name` | Primary ACM domain name | `string` | `null` | no |
| `subject_alternative_names` | Additional ACM SANs | `list(string)` | `[]` | no |
| `route53_zone_id` | Route 53 hosted zone ID for DNS validation | `string` | `null` | no |
| `create_dns_validation_records` | Create Route 53 CNAME records for validation | `bool` | `true` | no |
| `acm_validation_ttl` | TTL in seconds for validation records | `number` | `60` | no |
| `lambda_functions` | Map of Lambda functions (zipped from `source_dir` or S3 artifact) | `map(object(...))` | `{}` | no |
| `name_prefix` | Prefix for functions, roles, and log groups | `string` | `"platform"` | no |
| `tags` | Common tags applied to resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `acm_certificate_arn` | ARN of the ACM certificate |
| `acm_validated_certificate_arn` | ARN after DNS validation completes |
| `acm_validation_records` | CNAME validation records for external DNS |
| `lambda_function_arns` | Map of Lambda keys to ARNs |
| `lambda_function_names` | Map of Lambda keys to names |
| `lambda_log_group_names` | Map of Lambda keys to CloudWatch Log Group names |

## Operational Notes

* **Build artifacts:** Add `.build/` to `.gitignore` so locally packaged zips are not committed.
* **External DNS:** Set `create_dns_validation_records = false` and read `acm_validation_records` to create records outside Route 53.

```

