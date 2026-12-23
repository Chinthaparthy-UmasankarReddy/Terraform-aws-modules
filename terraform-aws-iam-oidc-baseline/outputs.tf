output "oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC provider."
  value       = local.oidc_provider_arn
}

output "role_arns" {
  description = "Map of role keys to IAM Role ARNs."
  value = {
    for k, r in aws_iam_role.terraform_cicd : k => r.arn
  }
}

output "role_names" {
  description = "Map of role keys to IAM Role names."
  value = {
    for k, r in aws_iam_role.terraform_cicd : k => r.name
  }
}