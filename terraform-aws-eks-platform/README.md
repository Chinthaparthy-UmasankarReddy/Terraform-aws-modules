### `terraform-aws-eks-platform/README.md`

```markdown
# terraform-aws-eks-platform

Wraps `terraform-aws-modules/eks/aws` with KMS envelope encryption, CloudWatch control-plane logging, explicit EKS Access Entries, IRSA enabled, core add-ons (`coredns`, `eks-pod-identity-agent`, `kube-proxy`, `vpc-cni`), GP3 encrypted managed node groups, and Pod Identity associations.

## Folder Structure

```text
terraform-aws-eks-platform/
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
module "eks_platform" {
  source = "../../"

  cluster_name                 = var.cluster_name
  kubernetes_version           = var.kubernetes_version
  vpc_id                       = var.vpc_id
  subnet_ids                   = var.subnet_ids
  kms_key_arn                  = var.kms_key_arn
  endpoint_private_access      = var.endpoint_private_access
  endpoint_public_access       = var.endpoint_public_access
  endpoint_public_access_cidrs = var.endpoint_public_access_cidrs
  access_entries               = var.access_entries
  managed_node_groups          = var.managed_node_groups
  pod_identity_associations    = var.pod_identity_associations
  tags                         = var.tags
}

```

## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `cluster_name` | Name of the Amazon EKS cluster | `string` | n/a | yes |
| `vpc_id` | VPC ID where the EKS cluster and node groups are deployed | `string` | n/a | yes |
| `subnet_ids` | Private subnet IDs for managed node groups and control-plane ENIs (at least 2 for HA) | `list(string)` | n/a | yes |
| `kms_key_arn` | Customer-managed KMS key ARN for secrets encryption, control-plane logs, and EBS | `string` | n/a | yes |
| `managed_node_groups` | Map of EKS managed node group configurations | `map(object(...))` | n/a | yes |
| `kubernetes_version` | Target Kubernetes control plane version | `string` | `"1.33"` | no |
| `endpoint_private_access` | Enable private API server endpoint access from inside the VPC | `bool` | `true` | no |
| `endpoint_public_access` | Enable public API server endpoint access | `bool` | `false` | no |
| `endpoint_public_access_cidrs` | CIDR blocks allowed to reach the public EKS API endpoint | `list(string)` | `[]` | no |
| `enabled_log_types` | EKS control plane log types exported to CloudWatch Logs | `list(string)` | `["api", "audit", "authenticator", "controllerManager", "scheduler"]` | no |
| `access_entries` | Map of IAM principals to cluster access policies for CI/CD and operators | `map(object(...))` | `{}` | no |
| `pod_identity_associations` | Map of Pod Identity associations linking Kubernetes ServiceAccounts to IAM roles | `map(object(...))` | `{}` | no |
| `eks_module_version` | Version constraint for upstream `terraform-aws-modules/eks/aws` | `string` | `"~> 21.0"` | no |
| `tags` | Common tags applied to EKS cluster, IAM roles, and add-ons | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `cluster_name` | Name of the EKS cluster |
| `cluster_arn` | ARN of the EKS cluster |
| `cluster_endpoint` | Kubernetes API server endpoint URL |
| `cluster_certificate_authority_data` | Base64-encoded CA certificate for the EKS cluster (sensitive) |
| `node_security_group_id` | Security group ID for EKS worker nodes (feed into Module 4 DB ingress) |
| `oidc_provider_arn` | OIDC provider ARN for IRSA workloads |
| `pod_identity_association_ids` | Map of Pod Identity association IDs |

## Operational & Security Notes

* **Explicit access entries:** `enable_cluster_creator_admin_permissions` is `false`; define `access_entries` with valid IAM/SSO principal ARNs so CI/CD and admins can reach the cluster.
* **Node volume sizing:** Keep `disk_size` at `20` GB or higher (e.g., `50`–`60` GB) for AL2023 nodes and container images.
* **Cleanup:** Remove `terraform.tfstate`, `terraform.tfstate.backup`, and `tfplan` files from `examples/complete/` before committing or tagging.

```