locals {
  common_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "data-layer"
      Engine    = "aurora-postgresql"
    },
    var.tags
  )
}