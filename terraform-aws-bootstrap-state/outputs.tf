output "state_bucket_name" {
  description = "Name of the S3 bucket for Terraform remote state."
  value       = aws_s3_bucket.state.bucket
}

output "state_bucket_arn" {
  description = "ARN of the S3 bucket for Terraform remote state."
  value       = aws_s3_bucket.state.arn
}

output "kms_key_arn" {
  description = "ARN of the KMS key encrypting the remote state."
  value       = aws_kms_key.state.arn
}