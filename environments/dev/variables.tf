variable "region" {
  description = "AWS region for this environment"
  type        = string
  default     = "ap-south-1"
}

variable "project" {
  description = "Short project name used in resource names"
  type        = string
  default     = "acme"
}

variable "environment" {
  description = "Environment name: dev, test or prod"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "vpc_cidr" {
  description = "VPC CIDR for this environment"
  type        = string
  default     = "10.20.0.0/16"
}
