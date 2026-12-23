aws_region                   = "ap-south-1"
cluster_name                 = "uma-devsecops-eks"
kubernetes_version           = "1.35"
vpc_id                       = "vpc-0df2b1f1914e4047a"
subnet_ids                   = ["subnet-0152558ad22fcf2dc", "subnet-0f09f23bb0547498e", "subnet-0e3af498b410d0ab5"] #["subnet-db-1a", "subnet-db-1b", "subnet-db-1c"]
kms_key_arn                  = "arn:aws:kms:ap-south-1:642433525364:key/f0c4f36b-90e0-4a30-b711-d256f2c36696"       #"arn:aws:kms:ap-south-1:123456789012:key/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
endpoint_private_access      = true
endpoint_public_access       = false
endpoint_public_access_cidrs = []

access_entries = {
  platform-admin = {
    principal_arn = "arn:aws:iam::642433525364:user/Reddy" #"arn:aws:iam::123456789012:role/tf-cicd-apply-eks"
    policy_arns = [
      "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
    ]
  }
}

managed_node_groups = {
  core = {
    instance_types = ["c7i-flex.large"] #["m6i.large"] #
    capacity_type  = "ON_DEMAND"
    min_size       = 1
    max_size       = 6
    desired_size   = 1
    disk_size      = 20 #60
    labels = {
      workload = "core"
    }
  }
}

pod_identity_associations = {
  external-secrets = {
    namespace       = "external-secrets"
    service_account = "external-secrets"
    role_arn        = "arn:aws:iam::642433525364:role/eks-external-secrets-role" #"arn:aws:iam::123456789012:role/eks-external-secrets-role"
  }
}

tags = {
  Environment = "prod"
  Owner       = "platform-devops"
}