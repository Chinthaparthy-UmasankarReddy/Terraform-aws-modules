#data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  #account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition
  oidc_url   = "https://token.actions.githubusercontent.com"

  oidc_provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : var.oidc_provider_arn

  common_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "iam-oidc-baseline"
    },
    var.tags
  )

  # Flatten custom inline-equivalent managed policies across all roles
  role_custom_policies = merge([
    for role_key, role_cfg in var.terraform_roles : {
      for policy_key, policy_json in role_cfg.custom_policy_jsons :
      "${role_key}/${policy_key}" => {
        role_key    = role_key
        policy_key  = policy_key
        policy_json = policy_json
      }
    }
  ]...)

  # Flatten AWS managed read-only policy attachments
  role_managed_attachments = merge([
    for role_key, role_cfg in var.terraform_roles : {
      for arn in role_cfg.read_only_policy_arns :
      "${role_key}|${arn}" => {
        role_key   = role_key
        policy_arn = arn
      }
    }
  ]...)
}