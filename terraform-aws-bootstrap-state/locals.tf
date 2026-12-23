#data "aws_caller_identity" "current" {}

locals {
  #account_id = data.aws_caller_identity.current.account_id

  common_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "bootstrap-state"
      Purpose   = "terraform-remote-state"
    },
    var.tags
  )
}