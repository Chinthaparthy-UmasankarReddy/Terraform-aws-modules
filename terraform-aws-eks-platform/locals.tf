locals {
  common_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "eks-platform"
    },
    var.tags
  )

  formatted_access_entries = {
    for k, entry in var.access_entries : k => {
      principal_arn = entry.principal_arn
      policy_associations = {
        for idx, arn in entry.policy_arns : "policy_${idx}" => {
          policy_arn = arn
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }
}