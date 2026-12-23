output "vpc_id" {
  description = "ID of the created VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "Primary IPv4 CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Map of AZ to public subnet ID."
  value = {
    for az, subnet in aws_subnet.public : az => subnet.id
  }
}

output "private_subnet_ids" {
  description = "Map of AZ to private subnet ID."
  value = {
    for az, subnet in aws_subnet.private : az => subnet.id
  }
}

output "database_subnet_ids" {
  description = "Map of AZ to isolated database subnet ID."
  value = {
    for az, subnet in aws_subnet.database : az => subnet.id
  }
}

output "private_route_table_ids" {
  description = "Map of AZ to private route table ID."
  value = {
    for az, rt in aws_route_table.private : az => rt.id
  }
}

output "nat_gateway_ids" {
  description = "Map of AZ to NAT Gateway ID."
  value = {
    for az, nat in aws_nat_gateway.this : az => nat.id
  }
}

output "flow_logs_log_group_name" {
  description = "CloudWatch Log Group name for VPC Flow Logs."
  value       = var.enable_flow_logs ? aws_cloudwatch_log_group.flow_logs[0].name : null
}