aws_region                         = "ap-south-1"
bucket_name                        = "myorg-prod-terraform-state-ap-south-1"
kms_alias_name                     = "myorg-terraform-state"
allowed_principal_arns             = []
noncurrent_version_expiration_days = 90

tags = {
  Environment = "shared"
  Owner       = "platform-devops"
}