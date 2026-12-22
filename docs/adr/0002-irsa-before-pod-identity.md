# 0002: IRSA first, EKS Pod Identity later

- Status: accepted
- Date: 2026-12-22

## Context

Pods need AWS permissions without stored access keys. AWS offers two ways: IAM Roles for Service Accounts (IRSA) and the newer EKS Pod Identity. AWS [recommends Pod Identity](https://docs.aws.amazon.com/eks/latest/userguide/service-accounts.html) whenever possible, because roles then do not depend on one cluster. IRSA remains supported on every EKS version.

## Decision

Start with IRSA. The platform these modules come from runs on it, so every role and trust policy is known to work. Pod Identity becomes an option once each controller has been tested with it.

## Trade-offs

- A role is tied to one cluster and has to be recreated for a new one. Terraform does that.
- The GitOps repo has to contain the ARN of each role. With Pod Identity it would not.
