# IAM for controllers that GitOps installs. Terraform owns the roles, GitOps owns the workloads;
# the service account names below are the contract between the two.

module "load_balancer_controller_role" {
  source            = "../irsa-role"
  name              = "${var.name}-lb-controller"
  oidc_provider_arn = module.eks.oidc_provider_arn
  namespace         = "kube-system"
  service_account   = "aws-load-balancer-controller"
  # Upstream file, unmodified: docs/install/iam_policy.json at v3.8.0
  policy_json              = file("${path.module}/policies/lb-controller-v3.8.0.json")
  permissions_boundary_arn = var.permissions_boundary_arn
}

data "aws_iam_policy_document" "cluster_autoscaler" {
  statement {
    actions = [
      "autoscaling:DescribeAutoScalingGroups",
      "autoscaling:DescribeAutoScalingInstances",
      "autoscaling:DescribeLaunchConfigurations",
      "autoscaling:DescribeScalingActivities",
      "ec2:DescribeImages",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeLaunchTemplateVersions",
      "ec2:GetInstanceTypesFromInstanceRequirements",
      "eks:DescribeNodegroup",
    ]
    resources = ["*"]
  }

  statement {
    actions = [
      "autoscaling:SetDesiredCapacity",
      "autoscaling:TerminateInstanceInAutoScalingGroup",
    ]
    resources = ["*"]

    # only this cluster's node groups
    condition {
      test     = "StringEquals"
      variable = "aws:ResourceTag/k8s.io/cluster-autoscaler/${var.name}"
      values   = ["owned"]
    }
  }
}

module "cluster_autoscaler_role" {
  source                   = "../irsa-role"
  name                     = "${var.name}-cluster-autoscaler"
  oidc_provider_arn        = module.eks.oidc_provider_arn
  namespace                = "kube-system"
  service_account          = "cluster-autoscaler"
  policy_json              = data.aws_iam_policy_document.cluster_autoscaler.json
  permissions_boundary_arn = var.permissions_boundary_arn
}

data "aws_iam_policy_document" "external_dns" {
  statement {
    actions   = ["route53:ChangeResourceRecordSets"]
    resources = [data.aws_route53_zone.this.arn]

    # only names under this platform's domain, even if the zone is shared
    condition {
      test     = "ForAllValues:StringLike"
      variable = "route53:ChangeResourceRecordSetsNormalizedRecordNames"
      values   = [var.domain, "*.${var.domain}"]
    }
  }

  statement {
    actions   = ["route53:ListResourceRecordSets", "route53:ListTagsForResources"]
    resources = [data.aws_route53_zone.this.arn]
  }

  statement {
    actions   = ["route53:ListHostedZones"]
    resources = ["*"]
  }
}

module "external_dns_role" {
  source                   = "../irsa-role"
  name                     = "${var.name}-external-dns"
  oidc_provider_arn        = module.eks.oidc_provider_arn
  namespace                = "external-dns"
  service_account          = "external-dns"
  policy_json              = data.aws_iam_policy_document.external_dns.json
  permissions_boundary_arn = var.permissions_boundary_arn
}
