### `terraform-aws-bootstrap-state/README.md`

```markdown
# terraform-aws-bootstrap-state

Provisions a customer-managed AWS KMS key and a hardened, versioned S3 bucket for Terraform remote state using **S3-native lockfiles (`use_lockfile = true`)** on Terraform 1.10+.

## Folder Structure

```text
terraform-aws-bootstrap-state/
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
        ├── terraform.tfvars
        └── backend.tf.example

```

## Requirements

| Name | Version |
| --- | --- |
| terraform | `>= 1.10.0` |
| aws | `~> 6.0` |

## Usage

See `examples/complete/` for the full wired example.

```hcl
module "tf_state" {
  source = "../../"

  bucket_name                        = var.bucket_name
  kms_alias_name                     = var.kms_alias_name
  allowed_principal_arns             = var.allowed_principal_arns
  noncurrent_version_expiration_days = var.noncurrent_version_expiration_days
  tags                               = var.tags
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

## Bootstrap & Cleanup Notes

* **Initial bootstrap:** Apply `examples/complete` with local state first, copy `backend.tf.example` to `backend.tf` with your bucket name, and run `terraform init -migrate-state`.
* **Do not commit state:** Remove `terraform.tfstate`, `terraform.tfstate.backup`, and `tfplan` artifacts before committing or tagging a release.

```
