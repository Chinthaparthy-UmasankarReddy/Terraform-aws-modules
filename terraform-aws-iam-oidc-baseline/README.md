### `terraform-aws-iam-oidc-baseline/README.md`

```markdown
# terraform-aws-iam-oidc-baseline

Configures the GitHub Actions OIDC identity provider (or reuses an existing one) and provisions least-privilege Terraform CI/CD execution roles with optional permission boundaries and scoped S3/KMS remote state access.

## Folder Structure

```text
terraform-aws-iam-oidc-baseline/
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
module "iam_oidc_baseline" {
  source = "../../"

  create_oidc_provider        = var.create_oidc_provider
  oidc_provider_arn           = var.oidc_provider_arn
  permission_boundary_arn     = var.permission_boundary_arn
  terraform_state_bucket_arn  = var.terraform_state_bucket_arn
  terraform_state_kms_key_arn = var.terraform_state_kms_key_arn
  terraform_roles             = var.terraform_roles
  tags                        = var.tags
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `terraform_state_bucket_arn` | ARN of the S3 bucket storing Terraform remote state | `string` | n/a | yes |
| `terraform_state_kms_key_arn` | ARN of the KMS key encrypting Terraform remote state | `string` | n/a | yes |
| `terraform_roles` | Map of CI/CD roles, OIDC `subject_claims`, state permissions, and policies | `map(object(...))` | n/a | yes |
| `create_oidc_provider` | Whether to create the GitHub Actions OIDC provider in this account | `bool` | `true` | no |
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

## Operational & Security Notes

* **Existing OIDC provider:** Set `create_oidc_provider = false` and supply `oidc_provider_arn` if an account-level GitHub OIDC provider already exists.
* **Least privilege & OIDC claims:** Separate read-only `plan` roles from `apply` roles bound to protected GitHub environments, and verify immutable vs. classic `sub` claims for newer or renamed repositories.
* **Cleanup:** Remove `terraform.tfstate`, numbered backups (e.g., `terraform.tfstate.*.backup`), and `tfplan` files before committing or tagging.

```
