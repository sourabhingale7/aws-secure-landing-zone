output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = aws_guardduty_detector.this.id
}

output "access_analyzer_arn" {
  description = "IAM Access Analyzer ARN"
  value       = aws_accessanalyzer_analyzer.this.arn
}

output "securityhub_standards" {
  description = "Security Hub standards enabled"
  value       = [for s in aws_securityhub_standards_subscription.this : s.standards_arn]
}
