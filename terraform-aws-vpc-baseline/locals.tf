data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, var.az_count)

  common_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "vpc-baseline"
    },
    var.tags
  )

  # Deterministic non-overlapping subnet CIDRs per tier
  public_subnets = {
    for idx, az in local.azs : az => {
      cidr = cidrsubnet(var.vpc_cidr, var.subnet_newbits, idx)
      az   = az
    }
  }

  private_subnets = {
    for idx, az in local.azs : az => {
      cidr = cidrsubnet(var.vpc_cidr, var.subnet_newbits, var.az_count + idx)
      az   = az
    }
  }

  database_subnets = var.create_database_subnets ? {
    for idx, az in local.azs : az => {
      cidr = cidrsubnet(var.vpc_cidr, var.subnet_newbits, (var.az_count * 2) + idx)
      az   = az
    }
  } : {}

  eks_cluster_tags = var.eks_cluster_name != null && var.eks_cluster_name != "" ? {
    "kubernetes.io/cluster/${var.eks_cluster_name}" = "shared"
  } : {}

  public_alb_tags = var.enable_alb_subnet_tags ? {
    "kubernetes.io/role/elb" = "1"
  } : {}

  private_alb_tags = var.enable_alb_subnet_tags ? {
    "kubernetes.io/role/internal-elb" = "1"
  } : {}

  nat_gateway_azs = (
    var.nat_gateway_mode == "per_az" ? local.azs :
    var.nat_gateway_mode == "single" ? [local.azs[0]] :
    []
  )

  flow_logs_log_group_name = "/aws/vpc-flow-logs/${var.name}"
}