### `terraform-aws-edge-and-serverless/README.md`

```markdown
# terraform-aws-edge-and-serverless

Provisions DNS-validated ACM certificates (with optional Route 53 validation records) and standardized AWS Lambda functions using `archive_file` zip packaging or pre-built S3 artifacts, KMS-encrypted CloudWatch log groups, X-Ray active tracing, least-privilege IAM policies, and optional VPC attachment.

## Folder Structure

```text
terraform-aws-edge-and-serverless/
├── versions.tf
├── variables.tf
├── locals.tf
├── main.tf
├── outputs.tf
├── src/
│   └── log-hygiene/
│       └── index.py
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
| archive | `~> 2.7` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the full wired example (`versions.tf`, `variables.tf`, `main.tf`, and `terraform.tfvars`).

```hcl
module "edge_and_serverless" {
  source = "../../"

  name_prefix                     = var.name_prefix
  create_acm_certificate          = var.create_acm_certificate
  domain_name                     = var.domain_name
  subject_alternative_names       = var.subject_alternative_names
  route53_zone_id                 = var.route53_zone_id
  create_dns_validation_records = var.create_dns_validation_records
  kms_key_arn                     = var.kms_key_arn
  lambda_functions                = var.lambda_functions
  tags                            = var.tags
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `kms_key_arn` | Customer-managed KMS key ARN for Lambda environment variables and CloudWatch log groups | `string` | n/a | yes |
| `create_acm_certificate` | Whether to provision an ACM certificate with DNS validation | `bool` | `true` | no |
| `domain_name` | Primary domain name for the ACM certificate | `string` | `null` | no |
| `subject_alternative_names` | Additional SANs for the ACM certificate | `list(string)` | `[]` | no |
| `route53_zone_id` | Route 53 hosted zone ID for DNS validation records | `string` | `null` | no |
| `create_dns_validation_records` | Create Route 53 CNAME records for validation | `bool` | `true` | no |
| `acm_validation_ttl` | TTL in seconds for ACM DNS validation records | `number` | `60` | no |
| `lambda_functions` | Map of standardized Lambda functions (`source_dir` zip or S3 artifact) | `map(object(...))` | `{}` | no |
| `name_prefix` | Prefix applied to Lambda functions, IAM roles, and log groups | `string` | `"platform"` | no |
| `tags` | Common tags applied to ACM, IAM, Lambda, and CloudWatch resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `acm_certificate_arn` | ARN of the provisioned ACM certificate |
| `acm_validated_certificate_arn` | ARN of the ACM certificate after DNS validation completes |
| `acm_validation_records` | DNS validation CNAME records for external DNS providers |
| `lambda_function_arns` | Map of Lambda logical keys to function ARNs |
| `lambda_function_names` | Map of Lambda logical keys to function names |
| `lambda_log_group_names` | Map of Lambda logical keys to CloudWatch Log Group names |

## Operational & Security Notes

* **Source path check:** Confirm `lambda_functions.<key>.source_dir` in `terraform.tfvars` points to a valid directory (such as `../../src/log-hygiene` or `./src/log-hygiene` depending on your working directory).
* **Build artifacts:** Keep `.build/` and `*.zip` ignored in `.gitignore` so packaged archives never enter Git.
* **Cleanup:** Remove `terraform.tfstate`, `terraform.tfstate.backup`, and `tfplan` files from `examples/complete/` before committing or tagging.

```
