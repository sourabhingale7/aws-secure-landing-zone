output "trail_arn" {
  description = "ARN of the multi-region CloudTrail trail"
  value       = aws_cloudtrail.main.arn
}

output "log_bucket_name" {
  description = "S3 bucket holding CloudTrail logs"
  value       = aws_s3_bucket.logs.id
}

output "kms_key_arn" {
  description = "KMS key that encrypts the logs"
  value       = aws_kms_key.logs.arn
}

output "cloudwatch_log_group_name" {
  description = "CloudWatch log group receiving CloudTrail events"
  value       = aws_cloudwatch_log_group.trail.name
}
