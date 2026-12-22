mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
}

run "only_the_named_service_account_can_use_the_role" {
  command = plan

  variables {
    name              = "platform-example"
    oidc_provider_arn = "arn:aws:iam::111122223333:oidc-provider/oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE"
    namespace         = "shop"
    service_account   = "orders"
    policy_json       = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
  }

  assert {
    condition = anytrue([
      for c in data.aws_iam_policy_document.trust.statement[0].condition :
      c.test == "StringEquals" && c.variable == "oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE:sub" && tolist(c.values) == tolist(["system:serviceaccount:shop:orders"])
    ])
    error_message = "The trust policy must name exactly one service account."
  }

  assert {
    condition     = length(aws_iam_role_policy.this) == 1 && length(aws_iam_role_policy_attachment.this) == 0
    error_message = "Only the inline policy was asked for."
  }
}
