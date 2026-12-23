aws_region                         = "ap-south-1"
cluster_identifier                 = "uma-devsecops-aurora-pg"
vpc_id                             = "vpc-0df2b1f1914e4047a"
database_subnet_ids                = ["subnet-0152558ad22fcf2dc", "subnet-0f09f23bb0547498e", "subnet-0e3af498b410d0ab5"] #["subnet-db-1a", "subnet-db-1b", "subnet-db-1c"]
allowed_security_group_ids         = ["sg-00b96517c34669652"]
engine_version                     = "16.6"
parameter_group_family             = "aurora-postgresql16"
database_name                      = "retail_db"
master_username                    = "pgadmin"
instance_class                     = "db.r6g.large"
instance_count                     = 2
kms_key_arn                        = "arn:aws:kms:ap-south-1:642433525364:key/f0c4f36b-90e0-4a30-b711-d256f2c36696" #"arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
backup_retention_period            = 1                                                                              #14
deletion_protection                = true
skip_final_snapshot                = false
enable_iam_database_authentication = true
force_ssl                          = true

extra_secret_names = {
  checkout-service = "prod/retail/aurora/checkout-service"
  orders-service   = "prod/retail/aurora/orders-service"
}

tags = {
  Environment = "prod"
  Owner       = "platform-devops"
}