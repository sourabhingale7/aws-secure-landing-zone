output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnets (load balancers only)"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnets for workloads"
  value       = aws_subnet.private[*].id
}

output "flow_log_group_name" {
  description = "CloudWatch log group with VPC flow logs"
  value       = aws_cloudwatch_log_group.flow_logs.name
}
