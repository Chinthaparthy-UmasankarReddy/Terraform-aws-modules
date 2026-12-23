output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = module.eks.cluster_name
}

output "cluster_arn" {
  description = "ARN of the EKS cluster."
  value       = module.eks.cluster_arn
}

output "cluster_endpoint" {
  description = "Kubernetes API server endpoint URL."
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded CA certificate for the EKS cluster."
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "node_security_group_id" {
  description = "Security group ID for EKS worker nodes (feed into Module 4 DB ingress)."
  value       = module.eks.node_security_group_id
}

output "oidc_provider_arn" {
  description = "OIDC provider ARN for IRSA workloads."
  value       = module.eks.oidc_provider_arn
}

output "pod_identity_association_ids" {
  description = "Map of Pod Identity association IDs."
  value = {
    for k, assoc in aws_eks_pod_identity_association.this : k => assoc.association_id
  }
}