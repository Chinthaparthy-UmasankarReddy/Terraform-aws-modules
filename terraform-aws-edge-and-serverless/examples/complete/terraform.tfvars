aws_region                    = "ap-south-1"
name_prefix                   = "uma-devsecops"
create_acm_certificate        = true
domain_name                   = "api.example.internal"
subject_alternative_names     = ["*.api.example.internal"]
route53_zone_id               = "Z0123456789ABCDEF"
create_dns_validation_records = true
kms_key_arn                   = "arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

lambda_functions = {
  log-hygiene = {
    description        = "Prunes stale artifacts and reports S3/EBS hygiene"
    runtime            = "python3.12"
    handler            = "handler.lambda_handler"
    source_dir         = "./src/log-hygiene"
    memory_size        = 256
    timeout            = 60
    log_retention_days = 90
    environment_variables = {
      LOG_LEVEL = "INFO"
    }
    policy_statements = [
      {
        sid       = "ReadAuditBuckets"
        effect    = "Allow"
        actions   = ["s3:ListBucket"]
        resources = ["arn:aws:s3:::myorg-prod-terraform-state-ap-south-1"]
      }
    ]
  }
}

tags = {
  Environment = "prod"
  Owner       = "platform-devops"
}