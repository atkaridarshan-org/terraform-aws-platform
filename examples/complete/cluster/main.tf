module "network" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/network?ref=v0.3.1"

  name               = var.name
  single_nat_gateway = var.single_nat_gateway
}

module "cluster" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/cluster?ref=v0.3.1"

  name                     = var.name
  kubernetes_version       = var.kubernetes_version
  vpc_id                   = module.network.vpc_id
  private_subnet_ids       = module.network.private_subnet_ids
  control_plane_subnet_ids = module.network.intra_subnet_ids
  api_allowed_cidrs        = var.api_allowed_cidrs
  admin_principal_arns     = var.admin_principal_arns
  hosted_zone              = var.hosted_zone
  domain                   = var.domain
}

# Kargo looks for new images and Kyverno checks their signatures, so both read the registry.
# Remove the ones this cluster does not run.
locals {
  registry_arn = coalesce(var.registry_arn, "arn:aws:ecr:${var.region}:${var.account_id}:repository/${var.name}")
}

data "aws_iam_policy_document" "registry_read" {
  statement {
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:DescribeImages",
      "ecr:DescribeRepositories",
      "ecr:GetDownloadUrlForLayer",
      "ecr:ListImages",
    ]
    resources = ["${local.registry_arn}/*"]
  }
}

module "registry_reader_role" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/irsa-role?ref=v0.3.1"
  for_each = {
    kargo   = "kargo-controller"
    kyverno = "kyverno-admission-controller"
  }

  name              = "${var.name}-registry-${each.key}"
  oidc_provider_arn = module.cluster.oidc_provider_arn
  namespace         = each.key
  service_account   = each.value
  policy_json       = data.aws_iam_policy_document.registry_read.json
}

# AWS access for one of your own workloads: a backup job that may add files under its own prefix,
# but not read, list or delete. Copy this pair for every workload that needs AWS, or remove it.
data "aws_iam_policy_document" "my_service_backup" {
  statement {
    actions   = ["s3:PutObject"]
    resources = ["arn:aws:s3:::${var.name}-backups-${var.account_id}/my-service/*"]
  }
}

module "my_service_backup_role" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/irsa-role?ref=v0.3.1"

  name              = "${var.name}-backup-my-service"
  oidc_provider_arn = module.cluster.oidc_provider_arn
  namespace         = "my-service"
  service_account   = "my-service-backup"
  policy_json       = data.aws_iam_policy_document.my_service_backup.json
}
