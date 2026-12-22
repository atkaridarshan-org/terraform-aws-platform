mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_data "aws_caller_identity" {
    defaults = { account_id = "111122223333", arn = "arn:aws:iam::111122223333:role/creator" }
  }
  mock_data "aws_partition" {
    defaults = { partition = "aws", dns_suffix = "amazonaws.com" }
  }
}

variables {
  name                     = "platform"
  kubernetes_version       = "1.36"
  vpc_id                   = "vpc-00000000000000000"
  private_subnet_ids       = ["subnet-00000000000000001", "subnet-00000000000000002"]
  control_plane_subnet_ids = ["subnet-00000000000000003", "subnet-00000000000000004"]
  api_allowed_cidrs        = ["203.0.113.10/32"]
  admin_principal_arns     = ["arn:aws:iam::111122223333:role/platform-admin"]
  hosted_zone              = "example.com"
  domain                   = "platform.example.com"
}

run "defaults" {
  command = plan

  assert {
    condition     = toset(keys(module.eks.access_entries)) == toset(["arn:aws:iam::111122223333:role/platform-admin"])
    error_message = "The cluster must have exactly the listed admins, and not its creator."
  }

  # GitOps values refer to these names
  assert {
    condition     = toset(keys(output.role_arns)) == toset(["aws-load-balancer-controller", "cluster-autoscaler", "external-dns"])
    error_message = "A service account was renamed or removed. That breaks the GitOps side."
  }

  assert {
    condition     = toset(one(data.aws_iam_policy_document.external_dns.statement[0].condition).values) == toset(["platform.example.com", "*.platform.example.com"])
    error_message = "external-dns may only change names under the platform's domain."
  }
}

run "open_api_is_refused" {
  command = plan

  variables {
    api_allowed_cidrs = ["203.0.113.10/32", "0.0.0.0/0"]
  }

  expect_failures = [var.api_allowed_cidrs]
}

run "session_arn_is_refused_as_admin" {
  command = plan

  variables {
    admin_principal_arns = ["arn:aws:sts::111122223333:assumed-role/platform-admin/me"]
  }

  expect_failures = [var.admin_principal_arns]
}

run "domain_outside_the_zone_is_refused" {
  command = plan

  variables {
    domain = "platform.example.org"
  }

  expect_failures = [var.domain]
}
