# argocd

Installs Argo CD and one root Application that follows your GitOps repo. From then on, everything else in the cluster comes from that repo.

```hcl
module "argocd" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/argocd?ref=v0.1.0"

  domain          = "platform.example.com"
  gitops_repo_url = "https://github.com/my-org/platform-gitops.git"
}
```

- The caller configures the `helm` provider. See [the example](../../examples/complete/argocd/providers.tf).
- Argo CD serves plain HTTP inside the cluster, so put a load balancer that ends TLS in front of it.
- Removing the module leaves everything the GitOps repo installed in place.
- The chart versions are fixed in `main.tf` and change with a release of this module.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| domain | Platform domain; Argo CD expects to be served at argocd.<domain> | `string` | n/a | yes |
| extra\_values | More values for the argo-cd chart, as YAML documents. Later ones win | `list(string)` | `[]` | no |
| gitops\_path | Folder in the GitOps repo that holds the first Applications | `string` | `"bootstrap"` | no |
| gitops\_repo\_url | Git repo that describes everything else in the cluster, for example https://github.com/my-org/platform-gitops.git | `string` | n/a | yes |
| gitops\_revision | Branch, tag or commit of the GitOps repo to follow | `string` | `"main"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| namespace | Namespace Argo CD runs in |
<!-- END_TF_DOCS -->
