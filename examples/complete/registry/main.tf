# Image repositories, and one role per service repo that its GitHub Actions use to push.
# A separate stack so that tearing down the cluster never deletes images.

module "registry" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/registry?ref=v0.3.1"

  name                        = var.name
  images                      = var.images
  pull_account_ids            = var.pull_account_ids
  create_github_oidc_provider = var.create_github_oidc_provider
}
