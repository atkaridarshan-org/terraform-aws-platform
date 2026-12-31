# irsa-role

An IAM role that exactly one Kubernetes service account can use (IRSA: IAM Roles for Service Accounts). Pods get short-lived AWS credentials this way, so no access key has to be stored in the cluster.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../docs/images/irsa-dark.svg">
  <img src="../../docs/images/irsa-light.svg" alt="The orders pod shows AWS a token from the cluster. The IAM role accepts only the namespace orders with the service account orders, and AWS returns short-lived credentials. With them the pod calls an AWS service, within the policy of the role. A pod with another service account is refused." width="100%">
</picture>

```hcl
module "orders_role" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/irsa-role?ref=v0.3.1"

  name              = "platform-orders"
  oidc_provider_arn = module.cluster.oidc_provider_arn
  namespace         = "orders"
  service_account   = "orders"
  policy_json       = data.aws_iam_policy_document.orders.json
}
```

Then annotate the service account with `eks.amazonaws.com/role-arn` and the output `arn`.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| managed\_policy\_arn | AWS managed policy to attach. Leave out when policy\_json is used | `string` | `null` | no |
| name | Name of the IAM role, and of its inline policy | `string` | n/a | yes |
| namespace | Kubernetes namespace of the service account | `string` | n/a | yes |
| oidc\_provider\_arn | ARN of the cluster's IAM OIDC provider, an output of the cluster module | `string` | n/a | yes |
| permissions\_boundary\_arn | Permissions boundary for the role. Only needed if your AWS account requires one | `string` | `null` | no |
| policy\_json | Inline policy document. Leave out when managed\_policy\_arn is used | `string` | `null` | no |
| service\_account | Name of the only service account that may use the role | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| arn | Value for the eks.amazonaws.com/role-arn annotation of the service account |
<!-- END_TF_DOCS -->
