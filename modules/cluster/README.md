# cluster

An EKS cluster ready for GitOps: one managed node group, the basic add-ons (DNS, networking with NetworkPolicies, EBS disks, metrics), a wildcard certificate for the platform's domain, and IAM roles for the controllers that GitOps installs.

The module creates the roles, and your GitOps repo installs the controllers. They meet at the name of the service account, so these names must match:

| Controller | Namespace | Service account | May |
|---|---|---|---|
| AWS Load Balancer Controller | `kube-system` | `aws-load-balancer-controller` | Manage load balancers (the policy published with controller v3.8.0) |
| Cluster Autoscaler | `kube-system` | `cluster-autoscaler` | Resize this cluster's node group |
| ExternalDNS | `external-dns` | `external-dns` | Change DNS names under `domain` |

Annotate each service account with `eks.amazonaws.com/role-arn` and the ARN from the output `role_arns`. For your own workloads, use [irsa-role](../irsa-role).

```hcl
module "cluster" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/cluster?ref=v0.3.1"

  name                     = "platform"
  kubernetes_version       = "1.36"
  vpc_id                   = module.network.vpc_id
  private_subnet_ids       = module.network.private_subnet_ids
  control_plane_subnet_ids = module.network.intra_subnet_ids
  api_allowed_cidrs        = ["203.0.113.10/32"]
  admin_principal_arns     = { platform-admin = "arn:aws:iam::111122223333:role/platform-admin" }
  hosted_zone              = "example.com"
  domain                   = "platform.example.com"
}
```

Only the listed admins can use the cluster. The identity that creates it gets no access of its own, so list it too if it also installs Argo CD.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| admin\_principal\_arns | Name => IAM role or user that becomes a cluster admin. Include the one that runs Terraform, because installing Argo CD needs it. Renaming an entry removes and recreates that access | `map(string)` | n/a | yes |
| api\_allowed\_cidrs | Networks that may reach the public Kubernetes API endpoint, for example your IP address as a /32 | `list(string)` | n/a | yes |
| control\_plane\_subnet\_ids | Subnets for the network interfaces of the control plane, in at least two availability zones | `list(string)` | n/a | yes |
| domain | Domain the platform owns inside the zone; every app gets <app>.<domain> | `string` | n/a | yes |
| hosted\_zone | Existing public Route 53 zone that the domain belongs to | `string` | n/a | yes |
| kubernetes\_version | Kubernetes version, for example 1.36. Raise it one minor version at a time | `string` | n/a | yes |
| name | Cluster name, used as a prefix for every role | `string` | n/a | yes |
| node\_count | Number of nodes. initial is only used at creation; afterwards the cluster autoscaler chooses between min and max | <pre>object({<br/>    min     = number<br/>    initial = number<br/>    max     = number<br/>  })</pre> | <pre>{<br/>  "initial": 3,<br/>  "max": 5,<br/>  "min": 2<br/>}</pre> | no |
| node\_instance\_types | Instance types for the nodes, x86 only. The type also limits how many pods fit on a node | `list(string)` | <pre>[<br/>  "t3a.large"<br/>]</pre> | no |
| permissions\_boundary\_arn | Permissions boundary for every role. Only needed if your AWS account requires one | `string` | `null` | no |
| private\_subnet\_ids | Subnets for nodes and pods, in at least two availability zones and with outbound internet access | `list(string)` | n/a | yes |
| vpc\_id | VPC to create the cluster in | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| certificate\_arn | Validated wildcard certificate for the load balancer |
| cluster\_name | Name of the cluster |
| oidc\_provider\_arn | Input for the irsa-role module, to give your own workloads access to AWS |
| role\_arns | Service account => value of its eks.amazonaws.com/role-arn annotation |
<!-- END_TF_DOCS -->
