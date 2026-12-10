# AWS Secure Landing Zone (Terraform)

[![Terraform security checks](https://github.com/sourabhingale7/aws-secure-landing-zone/actions/workflows/terraform-security.yml/badge.svg)](https://github.com/sourabhingale7/aws-secure-landing-zone/actions/workflows/terraform-security.yml)
![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.5-7B42BC)
![License](https://img.shields.io/badge/license-MIT-green)

Reusable Terraform modules that give a new AWS account a secure baseline on day one: tamper-evident audit logging, a segmented VPC with flow logs, and account-wide guardrails with threat detection. The design follows the **CIS AWS Foundations Benchmark** and the **AWS Well-Architected Security pillar**, and every pull request is scanned with **Checkov**, **Trivy** and **TFLint** before it can merge.

## What you get

```mermaid
flowchart LR
  subgraph Account["AWS account"]
    direction TB
    subgraph Logging["modules/logging"]
      CT["CloudTrail<br/>multi-region, log validation"] --> S3["S3 log bucket<br/>KMS, versioned, TLS-only,<br/>public access blocked"]
      CT --> CW["CloudWatch Logs"]
      KMS["KMS key<br/>auto-rotation"] -.encrypts.-> S3
    end
    subgraph Network["modules/network"]
      VPC["VPC"] --> PUB["Public subnets<br/>load balancers only"]
      VPC --> PRIV["Private subnets<br/>workloads, NAT egress"]
      VPC --> FL["Flow logs"]
      DSG["Default SG<br/>all rules removed"]
    end
    subgraph Baseline["modules/security-baseline"]
      GD["GuardDuty"]
      SH["Security Hub<br/>CIS + FSBP"]
      AA["IAM Access Analyzer"]
      PP["Password policy,<br/>EBS encryption,<br/>S3 account block"]
    end
  end
```

## Controls covered

| Area | Control | CIS AWS | Module |
|---|---|---|---|
| Identity | Password policy: length 14, reuse 24, complexity | 1.8, 1.9 | security-baseline |
| Identity | IAM Access Analyzer for external sharing | 1.20 | security-baseline |
| Storage | S3 Block Public Access for the whole account | 2.1.4 | security-baseline |
| Storage | EBS encryption by default | 2.2.1 | security-baseline |
| Logging | Multi-region CloudTrail with log file validation | 3.1, 3.2 | logging |
| Logging | CloudTrail encrypted with a rotating KMS key | 3.5, 3.6 | logging |
| Logging | Log bucket: versioned, TLS-only, no ACLs, no public access, lifecycle to Glacier | 2.1.1, 2.1.4 | logging |
| Logging | CloudTrail streamed to CloudWatch Logs for alerting | 3.4 | logging |
| Network | VPC flow logs for all traffic | 3.9 | network |
| Network | Default security group has no rules | 5.4 | network |
| Network | No automatic public IPs; workloads in private subnets | – | network |
| Detection | GuardDuty with S3 protection (optional malware scanning) | – | security-baseline |
| Detection | Security Hub with CIS v3.0 and AWS Foundational Best Practices | – | security-baseline |

## Usage

```bash
cd environments/dev
terraform init
terraform plan -var="project=acme" -var="region=ap-south-1"
terraform apply
```

Or use a module on its own:

```hcl
module "logging" {
  source      = "github.com/sourabhingale7/aws-secure-landing-zone//modules/logging?ref=v1.0.0"
  name_prefix = "acme-prod"
}
```

Before production use: turn on the S3 backend in `environments/dev/main.tf`, set `single_nat_gateway = false`, and for multiple accounts, run CloudTrail, GuardDuty and Security Hub from AWS Organizations delegated administrator accounts instead.

## Security pipeline

`.github/workflows/terraform-security.yml` runs on every push and pull request:

| Job | What it checks |
|---|---|
| `terraform fmt` / `validate` | Formatting and syntax for every module and environment |
| TFLint (+ AWS ruleset) | Provider-specific mistakes and Terraform best practice |
| Checkov | Hundreds of policy-as-code security checks; results go to the GitHub Security tab as SARIF |
| Trivy | Misconfiguration scan; fails the build on HIGH or CRITICAL findings |

Any check that is skipped on purpose is skipped inline with a written reason (`#checkov:skip=ID:reason`), so the exceptions are reviewable in the code.

## Cost note

Most of this is free or cheap. The main costs are the NAT gateway (about US$35 a month each), GuardDuty and Security Hub (usage-based, with 30-day free trials), and CloudWatch Logs ingestion. Run `terraform destroy` when you finish testing.

## Repository layout

```
modules/
  logging/            KMS, S3 log bucket, CloudTrail, CloudWatch Logs
  network/            VPC, subnets, NAT, route tables, flow logs, default SG
  security-baseline/  password policy, S3/EBS defaults, Access Analyzer, GuardDuty, Security Hub
environments/
  dev/                example root module that wires the three together
```

## Author

Sourabh Ingale, Cloud Security Engineer · AWS Solutions Architect Associate · Microsoft SC-500 · [LinkedIn](https://www.linkedin.com/in/soourabhingale7)
