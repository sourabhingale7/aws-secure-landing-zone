variable "name_prefix" {
  description = "Prefix for resource names, e.g. acme-dev"
  type        = string
}

variable "securityhub_standards" {
  description = "Security Hub standards to subscribe to (path after 'standards/')"
  type        = list(string)
  default     = [
    "aws-foundational-security-best-practices/v/1.0.0",
    "cis-aws-foundations-benchmark/v/3.0.0",
  ]
}

variable "enable_malware_protection" {
  description = "Turn on GuardDuty Malware Protection for EBS (extra cost)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}
