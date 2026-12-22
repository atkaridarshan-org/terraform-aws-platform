# registry

One ECR repository per image, and one IAM role per image that GitHub Actions uses to push it. GitHub proves which repo a workflow runs in, so no AWS access key is stored in GitHub.

- Only `main` and tags that start with `v` can push. Pull requests cannot.
- A tag never changes once it is pushed. Signature tags (`sha256-*`) are the exception.
- The newest 50 `main-*` builds are kept, and every other tag forever.

```hcl
module "registry" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/registry?ref=v0.3.0"

  name = "platform"
  images = {
    orders = "repo:my-org/orders"
  }
}
```

The value of each image is how GitHub identifies the repo. Look it up instead of guessing, because newer repos also have numeric IDs in it:

```bash
gh api repos/<owner>/<repo>/actions/oidc/customization/sub --jq .sub_claim_prefix
```

An AWS account can have only one identity provider for GitHub. If yours already has it, set `create_github_oidc_provider = false`.

If a cluster in another AWS account runs these images, list that account in `pull_account_ids`. It can then pull and list images, but not push. In that account, a role still needs permission of its own, which EKS nodes from the [cluster](../cluster) module have.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| create\_github\_oidc\_provider | Create the account's identity provider for GitHub Actions. Set to false if the account already has one | `bool` | `true` | no |
| images | Image name => how GitHub identifies the repo that may push it, for example repo:my-org/my-service. The README says how to look it up | `map(string)` | n/a | yes |
| name | Platform name. Repositories are called <name>/<image> and roles <name>-push-<image> | `string` | n/a | yes |
| permissions\_boundary\_arn | Permissions boundary for every role. Only needed if your AWS account requires one | `string` | `null` | no |
| pull\_account\_ids | Other AWS accounts whose clusters may pull these images, for example the non-prod account | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| push\_role\_arns | Image name => role for the GitHub Actions workflow that pushes it |
| repository\_urls | Image name => address to push to and pull from |
<!-- END_TF_DOCS -->
