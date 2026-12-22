# 0001: Modules, one complete example, and separate states

- Status: accepted
- Date: 2026-12-22

## Context

Teams need a working setup to copy, but copied code drifts: a fix in one copy never reaches the others. Putting everything in one Terraform state has its own problems. A mistake can destroy unrelated resources, and installing Argo CD needs a cluster that does not exist yet when the plan is made.

## Decision

- The logic lives in modules. The example, and any real setup, holds only settings, the state location and calls to modules at a fixed version.
- All modules live in one repo with one version, because they are tested and released together. HashiCorp suggests one repo per module, which pays off once modules have different owners or release rhythms.
- The example has five states. Images and backups must outlive the cluster, and Argo CD needs the cluster first.
- One folder per environment, not Terraform workspaces, so each has its own settings, state and, ideally, AWS account.
- The state and backup buckets are plain resources in the example. A module around one bucket would only pass values through.
- Terraform creates the IAM roles, and GitOps installs the controllers that use them. The service account name is the contract.
- Community modules for the VPC and EKS, at exact versions.

## Trade-offs

- A change to a module reaches a real setup only after a release and a version change there. That is slower, but nothing changes unexpectedly.
- Cluster Autoscaler instead of Karpenter: it needs fewer IAM permissions, but only adds nodes of the types that were chosen up front.
- `permissions_boundary_arn` is an optional input for accounts whose rules require one. The example does not use it.
