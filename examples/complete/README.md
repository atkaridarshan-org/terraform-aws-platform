# Complete example

A whole platform on AWS: network, EKS cluster, image registry, backup bucket and Argo CD. Copy this folder into a private repo of your own and fill in the settings.

## What it creates

| Folder | Creates | Separate because |
|---|---|---|
| `bootstrap/` | The S3 bucket for the state of the other folders | It has to exist first |
| `registry/` | ECR repositories, and roles for GitHub Actions to push to them | Images must outlive the cluster |
| `backups/` | S3 bucket for database backups, kept for 30 days | Backups must outlive the cluster |
| `cluster/` | VPC, EKS, IAM roles for controllers, wildcard certificate | |
| `argocd/` | Argo CD, which then installs the rest from your GitOps repo | It needs a cluster that already exists |

Each folder has its own state file, so a mistake in one cannot destroy another.

**Cost:** about 270 USD a month in `us-east-1` with the example settings (control plane 73, three nodes 165, one NAT gateway 33). Load balancers, disks, logs and traffic come on top. It is billed for every hour it exists.

## Before you start

- Terraform 1.11 or later, the AWS CLI and kubectl. The teardown script also needs jq.
- AWS credentials in the environment, for example `export AWS_PROFILE=...`, for a role that may create IAM roles, VPCs and EKS clusters. Regions in AWS GovCloud and China are not supported.
- A public hosted zone in Route 53.
- A Git repo for Argo CD to follow, with at least one Application or manifest in the folder that `gitops_path` names.

## Settings

```bash
cp settings.tfvars.example settings.tfvars
cp backend.hcl.example backend.hcl
```

Fill in both. They hold no secrets, so commit them to your private repo: changes then go through review. Never put a password or key in them, because Terraform would store it in the state as plain text.

Every folder reads the same `settings.tfvars` and uses only part of it. Terraform warns about "undeclared variables", which is harmless.

## Create it

Read each plan before you confirm it.

1. State bucket, once. Its own state is a local file, `bootstrap/terraform.tfstate`. Keep a copy.

   ```bash
   terraform -chdir=bootstrap init
   terraform -chdir=bootstrap apply -var-file=../settings.tfvars
   ```

2. Registry and backups:

   ```bash
   terraform -chdir=registry init -backend-config=../backend.hcl
   terraform -chdir=registry apply -var-file=../settings.tfvars
   terraform -chdir=backups init -backend-config=../backend.hcl
   terraform -chdir=backups apply -var-file=../settings.tfvars
   ```

3. Cluster:

   ```bash
   terraform -chdir=cluster init -backend-config=../backend.hcl
   terraform -chdir=cluster apply -var-file=../settings.tfvars
   $(terraform -chdir=cluster output -raw configure_kubectl)
   kubectl get nodes
   ```

4. Argo CD:

   ```bash
   terraform -chdir=argocd init -backend-config=../backend.hcl
   terraform -chdir=argocd apply -var-file=../settings.tfvars
   ```

   If the GitOps repo is private, [give Argo CD access to it](https://argo-cd.readthedocs.io/en/stable/operator-manual/declarative-setup/#repositories). Until then, the root Application shows an error.

5. Put the outputs of `cluster/` (VPC ID, certificate ARN, role ARNs) into the values of your GitOps repo.

You now have a cluster with Argo CD. The load balancer controller, ExternalDNS and the autoscaler are yours to install from the GitOps repo; [the cluster module](../../modules/cluster) lists the names they must use. If you also run Kargo or Kyverno, their roles are in `cluster/main.tf`.

## Another environment

The usual split is one cluster for prod and one for everything else, ideally in two AWS accounts. Copy the folder once for each, with its own `name`, `domain`, settings and state bucket. Environments then share no state, and you can try a new module version in non-prod before prod.

Three settings connect them:

- **One registry.** Prod must run exactly the image that was tested, so only one environment applies `registry/`. Use prod, so that it never depends on the other. List the other account there in `pull_account_ids`, and leave `registry/` out of the other copy.
- **`registry_arn`** in the other environment points at that registry.
- **`gitops_path`** gives each cluster its own folder in the GitOps repo, such as `clusters/prod/bootstrap`.

In one AWS account this works too. The names must then differ, and `pull_account_ids` stays empty.

## For production

- Set `single_nat_gateway = false`. It adds about 33 USD a month plus traffic.
- Use steady instance types such as `m7a.large` instead of the burstable `t3a.large`, through `node_instance_types` in `cluster/main.tf`.
- Keep secrets in AWS Secrets Manager and let the [External Secrets Operator](https://external-secrets.io) copy them into the cluster. Use the `irsa-role` module to limit each namespace to its own secrets.
- Upgrade Kubernetes before standard support ends. After that, the control plane costs 0.60 USD an hour instead of 0.10.

## Remove it

```bash
scripts/teardown.sh
```

It asks for the cluster name, then deletes DNS records, load balancers, Argo CD and the cluster, **with all data in it**. The state bucket, images and backups stay. DNS records and load balancers go first because controllers created them outside Terraform. Load balancers also block the VPC from being deleted.
