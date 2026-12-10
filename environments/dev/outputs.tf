output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "private_subnet_ids" {
  description = "Private subnets for workloads"
  value       = module.network.private_subnet_ids
}

output "cloudtrail_bucket" {
  description = "S3 bucket holding CloudTrail logs"
  value       = module.logging.log_bucket_name
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = module.security_baseline.guardduty_detector_id
}
