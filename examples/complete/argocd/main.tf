# Installs Argo CD and points it at the GitOps repo. Everything else in the cluster comes from there.
# A separate stack because its providers need a cluster that already exists.

module "argocd" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/argocd?ref=v0.3.1"

  domain          = var.domain
  gitops_repo_url = var.gitops_repo_url
  gitops_path     = var.gitops_path
}
