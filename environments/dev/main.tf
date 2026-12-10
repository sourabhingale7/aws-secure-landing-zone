terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.40, < 6.0"
    }
  }

  # Store state remotely with locking. Fill in your own bucket, then run `terraform init`.
  # backend "s3" {
  #   bucket       = "acme-terraform-state-111122223333"
  #   key          = "landing-zone/dev.tfstate"
  #   region       = "eu-west-2"
  #   encrypt      = true
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = local.tags
  }
}

locals {
  name_prefix = "${var.project}-${var.environment}"
  tags        = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
    Repository  = "aws-secure-landing-zone"
  }
}

module "logging" {
  source        = "../../modules/logging"
  name_prefix   = local.name_prefix
  force_destroy = var.environment != "prod"
}

module "network" {
  source             = "../../modules/network"
  name_prefix        = local.name_prefix
  cidr_block         = var.vpc_cidr
  az_count           = 2
  single_nat_gateway = var.environment != "prod"
}

module "security_baseline" {
  source      = "../../modules/security-baseline"
  name_prefix = local.name_prefix
}
