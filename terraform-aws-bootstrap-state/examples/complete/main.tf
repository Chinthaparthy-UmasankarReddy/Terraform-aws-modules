provider "aws" {
  region = var.aws_region
}

module "tf_state" {
  source = "../.."

  bucket_name                        = var.bucket_name
  kms_alias_name                     = var.kms_alias_name
  allowed_principal_arns             = var.allowed_principal_arns
  noncurrent_version_expiration_days = var.noncurrent_version_expiration_days
  tags                               = var.tags
}

# provider "aws" {
#   region = "ap-south-1"
# }

# module "tf_state" {
#   source = "../.."

#   bucket_name    = "myorg-prod-terraform-state-ap-south-1"
#   kms_alias_name = "myorg-terraform-state"

#   tags = {
#     Environment = "shared"
#     Owner       = "platform-devops"
#   }
# }