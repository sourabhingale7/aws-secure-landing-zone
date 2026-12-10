###############################################################################
# Account-level guardrails: identity hygiene, encryption defaults and threat
# detection. Each block notes the CIS AWS Foundations control it covers.
###############################################################################

data "aws_region" "current" {}
data "aws_partition" "current" {}

# CIS 1.8 / 1.9: strong password policy for any remaining IAM users.
resource "aws_iam_account_password_policy" "this" {
  minimum_password_length        = 14
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  password_reuse_prevention      = 24
  max_password_age               = 90
}

# CIS 2.1.4: block public access to every S3 bucket in the account.
resource "aws_s3_account_public_access_block" "this" {
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

# CIS 2.2.1: encrypt every new EBS volume in this region.
resource "aws_ebs_encryption_by_default" "this" {
  enabled = true
}

# Finds resources shared outside the account (CIS 1.20).
resource "aws_accessanalyzer_analyzer" "this" {
  analyzer_name = "${var.name_prefix}-account-analyzer"
  type          = "ACCOUNT"
  tags          = var.tags
}

# Threat detection from CloudTrail, VPC flow logs and DNS logs.
resource "aws_guardduty_detector" "this" {
  #checkov:skip=CKV2_AWS_3:Single-account baseline; with AWS Organizations, enable GuardDuty from a delegated administrator for all accounts and regions.
  enable                       = true
  finding_publishing_frequency = "FIFTEEN_MINUTES"
  tags                         = var.tags
}

resource "aws_guardduty_detector_feature" "s3" {
  detector_id = aws_guardduty_detector.this.id
  name        = "S3_DATA_EVENTS"
  status      = "ENABLED"
}

resource "aws_guardduty_detector_feature" "malware" {
  detector_id = aws_guardduty_detector.this.id
  name        = "EBS_MALWARE_PROTECTION"
  status      = var.enable_malware_protection ? "ENABLED" : "DISABLED"
}

# Security Hub collects findings and scores the account against standards.
resource "aws_securityhub_account" "this" {
  enable_default_standards  = false
  auto_enable_controls      = true
  control_finding_generator = "SECURITY_CONTROL"
}

resource "aws_securityhub_standards_subscription" "this" {
  for_each      = toset(var.securityhub_standards)
  standards_arn = "arn:${data.aws_partition.current.partition}:securityhub:${data.aws_region.current.name}::standards/${each.value}"

  depends_on = [aws_securityhub_account.this]
}
