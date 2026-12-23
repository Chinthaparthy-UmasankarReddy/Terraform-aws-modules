aws_region                  = "ap-south-1"
create_oidc_provider        = true
oidc_provider_arn           = null
permission_boundary_arn     = null
terraform_state_bucket_arn  = "arn:aws:s3:::myorg-prod-terraform-state-ap-south-1"
terraform_state_kms_key_arn = "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

plan_repo_subjects = [
  "repo:myorg/infra-platform:pull_request"
]

apply_vpc_subjects = [
  "repo:myorg/infra-platform:environment:prod-vpc"
]

vpc_manage_actions = [
  "ec2:*Vpc*",
  "ec2:*Subnet*",
  "ec2:*RouteTable*",
  "ec2:*InternetGateway*",
  "ec2:*NatGateway*",
  "ec2:CreateTags",
  "ec2:DeleteTags",
  "logs:CreateLogGroup",
  "logs:PutRetentionPolicy"
]

tags = {
  Environment = "shared"
  Owner       = "platform-devops"
}