variable "name_prefix" {
  description = "Prefix for resource names, e.g. acme-dev"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.name_prefix))
    error_message = "Use 3-30 lowercase letters, digits or hyphens (it becomes part of an S3 bucket name)."
  }
}

variable "log_retention_days" {
  description = "Days to keep CloudTrail logs in S3 before they expire"
  type        = number
  default     = 365

  validation {
    condition     = var.log_retention_days >= 365
    error_message = "Keep audit logs for at least a year."
  }
}

variable "cloudwatch_retention_days" {
  description = "Days to keep the CloudWatch Logs copy of CloudTrail"
  type        = number
  default     = 365
}

variable "cloudwatch_kms_key_arn" {
  description = "Optional KMS key for the CloudWatch log group (its key policy must allow logs.<region>.amazonaws.com)"
  type        = string
  default     = null
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete a non-empty log bucket. Keep false outside labs."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {}
}
