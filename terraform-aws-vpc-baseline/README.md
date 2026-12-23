### `terraform-aws-vpc-baseline/README.md`

```markdown
# terraform-aws-vpc-baseline

Provisions a multi-AZ AWS VPC with deterministic `cidrsubnet`-allocated public, private, and isolated database subnets, configurable NAT gateway topologies (`none`, `single`, `per_az`), EKS/ALB discovery tags, and KMS-encrypted CloudWatch VPC Flow Logs.

## Folder Structure

```text
terraform-aws-vpc-baseline/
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
module "vpc_baseline" {
  source = "../../"

  name                     = var.vpc_name
  vpc_cidr                 = var.vpc_cidr
  az_count                 = var.az_count
  subnet_newbits           = var.subnet_newbits
  create_database_subnets  = var.create_database_subnets
  nat_gateway_mode         = var.nat_gateway_mode
  eks_cluster_name         = var.eks_cluster_name
  enable_alb_subnet_tags   = var.enable_alb_subnet_tags
  enable_flow_logs         = var.enable_flow_logs
  flow_logs_retention_days = var.flow_logs_retention_days
  flow_logs_kms_key_arn    = var.flow_logs_kms_key_arn
  flow_logs_traffic_type   = var.flow_logs_traffic_type
  tags                     = var.tags
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `name` | Base name for the VPC and associated network resources | `string` | n/a | yes |
| `vpc_cidr` | Primary IPv4 CIDR block for the VPC | `string` | n/a | yes |
| `az_count` | Number of Availability Zones to span (`2`–`4`) | `number` | `3` | no |
| `subnet_newbits` | CIDR bit increment added to `vpc_cidr` per subnet tier | `number` | `4` | no |
| `create_database_subnets` | Whether to provision isolated database subnets | `bool` | `true` | no |
| `nat_gateway_mode` | NAT topology: `none`, `single`, or `per_az` | `string` | `"per_az"` | no |
| `enable_dns_hostnames` | Enable DNS hostnames in the VPC | `bool` | `true` | no |
| `enable_dns_support` | Enable DNS resolution in the VPC | `bool` | `true` | no |
| `eks_cluster_name` | Optional EKS cluster name for `kubernetes.io/cluster/<name>` subnet tags | `string` | `null` | no |
| `enable_alb_subnet_tags` | Apply AWS Load Balancer Controller discovery tags on public/private subnets | `bool` | `true` | no |
| `enable_flow_logs` | Enable VPC Flow Logs sent to CloudWatch Logs | `bool` | `true` | no |
| `flow_logs_retention_days` | CloudWatch Log Group retention in days | `number` | `90` | no |
| `flow_logs_kms_key_arn` | KMS CMK ARN required when `enable_flow_logs` is `true` | `string` | `null` | no |
| `flow_logs_traffic_type` | Traffic captured by Flow Logs: `ALL`, `ACCEPT`, or `REJECT` | `string` | `"ALL"` | no |
| `tags` | Common tags applied to VPC and child resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `vpc_id` | ID of the created VPC |
| `vpc_cidr_block` | Primary IPv4 CIDR block of the VPC |
| `public_subnet_ids` | Map of AZ to public subnet ID |
| `private_subnet_ids` | Map of AZ to private subnet ID |
| `database_subnet_ids` | Map of AZ to isolated database subnet ID |
| `private_route_table_ids` | Map of AZ to private route table ID |
| `nat_gateway_ids` | Map of AZ to NAT Gateway ID |
| `flow_logs_log_group_name` | CloudWatch Log Group name for VPC Flow Logs |

## Operational & Security Notes

* **KMS key policy for CloudWatch Logs:** Ensure `flow_logs_kms_key_arn` allows `logs.<region>.amazonaws.com` to encrypt and decrypt log groups in the target region.
* **Subnet IP sizing:** Adjust `subnet_newbits` (e.g., `6` for `/22` or `7` for `/23` on a `/16`) if your VPC CIDR needs more tiers or smaller blocks.
* **Cleanup:** Remove `terraform.tfstate`, `terraform.tfstate.backup`, and `tfplan` files from `examples/complete/` before committing or tagging.

```
