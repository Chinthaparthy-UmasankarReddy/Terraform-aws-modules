provider "aws" {
  region = var.aws_region
}

module "iam_oidc_baseline" {
  source = "../.."

  create_oidc_provider        = var.create_oidc_provider
  oidc_provider_arn           = var.oidc_provider_arn
  permission_boundary_arn     = var.permission_boundary_arn
  terraform_state_bucket_arn  = var.terraform_state_bucket_arn
  terraform_state_kms_key_arn = var.terraform_state_kms_key_arn

  terraform_roles = {
    plan-platform = {
      description        = "Read-only Terraform plan role for PR checks"
      subject_claims     = var.plan_repo_subjects
      allow_state_write  = false
      state_key_prefixes = ["platform/*.tfstate"]
      read_only_policy_arns = [
        "arn:aws:iam::aws:policy/ReadOnlyAccess"
      ]
    }

    apply-vpc = {
      description        = "Scoped Terraform apply role for VPC baseline"
      subject_claims     = var.apply_vpc_subjects
      allow_state_write  = true
      state_key_prefixes = ["platform/vpc/*.tfstate", "platform/vpc/*.tflock"]
      custom_policy_jsons = {
        vpc = jsonencode({
          Version = "2012-10-17"
          Statement = [
            {
              Sid      = "ManageVPCAndFlowLogs"
              Effect   = "Allow"
              Action   = var.vpc_manage_actions
              Resource = "*"
            }
          ]
        })
      }
    }
  }

  tags = var.tags
}






















# provider "aws" {
#   region = "ap-south-1"
# }

# module "iam_oidc_baseline" {
#   source = "../.."

#   create_oidc_provider        = true
#   terraform_state_bucket_arn  = "arn:aws:s3:::myorg-prod-terraform-state-ap-south-1"
#   terraform_state_kms_key_arn = "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

#   terraform_roles = {
#     plan-platform = {
#       description        = "Read-only Terraform plan role for PR checks"
#       subject_claims     = ["repo:myorg/infra-platform:pull_request"]
#       allow_state_write  = false
#       state_key_prefixes = ["platform/*.tfstate"]
#       read_only_policy_arns = [
#         "arn:aws:iam::aws:policy/ReadOnlyAccess"
#       ]
#     }

#     apply-vpc = {
#       description        = "Scoped Terraform apply role for VPC baseline"
#       subject_claims     = ["repo:myorg/infra-platform:environment:prod-vpc"]
#       allow_state_write  = true
#       state_key_prefixes = ["platform/vpc/*.tfstate", "platform/vpc/*.tflock"]
#       custom_policy_jsons = {
#         vpc = jsonencode({
#           Version = "2012-10-17"
#           Statement = [
#             {
#               Sid    = "ManageVPCAndFlowLogs"
#               Effect = "Allow"
#               Action = [
#                 "ec2:*Vpc*",
#                 "ec2:*Subnet*",
#                 "ec2:*RouteTable*",
#                 "ec2:*InternetGateway*",
#                 "ec2:*NatGateway*",
#                 "ec2:CreateTags",
#                 "ec2:DeleteTags",
#                 "logs:CreateLogGroup",
#                 "logs:PutRetentionPolicy"
#               ]
#               Resource = "*"
#             }
#           ]
#         })
#       }
#     }
#   }

#   tags = {
#     Environment = "shared"
#     Owner       = "platform-devops"
#   }
# }