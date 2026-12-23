aws_region               = "ap-south-1"
vpc_name                 = "uma-devsecops-vpc"
vpc_cidr                 = "10.20.0.0/16"
az_count                 = 3
subnet_newbits           = 4
create_database_subnets  = true
nat_gateway_mode         = "per_az"
eks_cluster_name         = "uma-devsecops-eks"
enable_alb_subnet_tags   = true
enable_flow_logs         = true
flow_logs_retention_days = 90
flow_logs_kms_key_arn    = "arn:aws:kms:ap-south-1:642433525364:key/f0c4f36b-90e0-4a30-b711-d256f2c36696" # "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
flow_logs_traffic_type   = "ALL"

tags = {
  Environment = "prod"
  Owner       = "platform-devops"
}