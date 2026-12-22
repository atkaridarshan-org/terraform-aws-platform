mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_data "aws_iam_openid_connect_provider" {
    defaults = { arn = "arn:aws:iam::111122223333:oidc-provider/existing" }
  }
}

variables {
  name   = "platform"
  images = { orders = "repo:my-org/orders" }
}

run "only_main_and_version_tags_can_push" {
  command = plan

  assert {
    condition = anytrue([
      for c in data.aws_iam_policy_document.trust["orders"].statement[0].condition :
      c.variable == "token.actions.githubusercontent.com:sub" && toset(c.values) == toset(["repo:my-org/orders:ref:refs/heads/main", "repo:my-org/orders:ref:refs/tags/v*"])
    ])
    error_message = "The trust policy must allow main and v* tags of the one repo, and nothing else."
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.github) == 1
    error_message = "The GitHub identity provider is created by default."
  }
}

run "existing_identity_provider_is_used" {
  command = plan

  variables {
    create_github_oidc_provider = false
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.github) == 0 && local.github_oidc_provider_arn == "arn:aws:iam::111122223333:oidc-provider/existing"
    error_message = "The existing identity provider must be used, not a new one."
  }
}

run "wildcard_repo_is_refused" {
  command = plan

  variables {
    images = { orders = "repo:my-org/*" }
  }

  expect_failures = [var.images]
}
