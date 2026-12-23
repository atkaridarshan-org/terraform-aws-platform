# terraform-aws-platform

Terraform modules for running a Kubernetes platform on AWS: a network, an EKS cluster, an image registry that GitHub Actions can push to, and Argo CD to install everything else. A complete example shows how they fit together.

Owned by `platform-team`.

> **Status: v0.x.** Every change is tested against a fake AWS provider. The network, cluster and Argo CD modules of v0.2.0 have also created, removed and rebuilt a live platform. A full create and destroy of the example in a real account is still to be done, and v1.0.0 waits for it.

## Start here

- **You want a whole platform:** copy [examples/complete](examples/complete) and follow its README.
- **You already have some of it:** use single modules.

| Module | Creates |
|---|---|
| [network](modules/network) | VPC with subnets for EKS, NAT and a free S3 endpoint |
| [cluster](modules/cluster) | EKS, nodes, add-ons, wildcard certificate, IAM roles for common controllers |
| [irsa-role](modules/irsa-role) | IAM role for one Kubernetes service account |
| [registry](modules/registry) | ECR repositories, and roles for GitHub Actions to push to them |
| [argocd](modules/argocd) | Argo CD, and the root Application that follows your GitOps repo |

## How it fits together

```mermaid
flowchart LR
  tf[Terraform] --> aws[AWS: network, EKS, IAM roles, ECR, S3]
  tf --> argo[Argo CD]
  git[Your GitOps repo] --> argo
  argo --> rest[Everything else in the cluster]
```

Terraform creates what lives in AWS and installs Argo CD. Everything else in the cluster comes from Git, so the two tools never manage the same object. The reasons are in [docs/adr](docs/adr).

## Versions

All modules are released together, as one Git tag. Always use a tag, never `main`:

```hcl
source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/network?ref=v0.3.0"
```

Until v1.0.0, a minor version can contain breaking changes. The [releases](https://github.com/atkaridarshan-org/terraform-aws-platform/releases) say what changed.

## Work on it

```bash
scripts/test.sh   # needs terraform, tflint, terraform-docs and shellcheck, but no AWS account
```

- The tables in the module READMEs are generated. After changing a variable or output, run `for m in modules/*/; do terraform-docs --config .terraform-docs.yml "$m"; done`.
- CI also runs a security scan with Trivy. An accepted finding goes in `.trivyignore.yaml`, with the reason.
- To release, change every `?ref=` to the new version in a pull request, merge it, and push the tag. The release fails if they differ.
- Never commit account IDs, domains or other real settings.

See the organization's [contributing guide](https://github.com/atkaridarshan-org/.github/blob/main/CONTRIBUTING.md) for the rest.

## License

[MIT](LICENSE)
