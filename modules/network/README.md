# network

A VPC laid out for EKS, in two availability zones. Each zone has three subnets: public for load balancers and NAT, private for nodes and pods, and one without internet access for the control plane. An S3 endpoint, which is free, keeps image downloads and other S3 traffic off the NAT gateway.

By default every zone has its own NAT gateway, so a failing zone does not cut the other one off. Each gateway is billed per hour plus traffic; set `single_nat_gateway = true` where saving that matters more.

```hcl
module "network" {
  source = "git::https://github.com/atkaridarshan-org/terraform-aws-platform.git//modules/network?ref=v0.3.0"

  name = "platform"
}
```

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| cidr | IPv4 range of the VPC. Must not overlap with networks it will be connected to | `string` | `"10.0.0.0/16"` | no |
| name | Name of the VPC, used as a prefix for everything in it | `string` | n/a | yes |
| single\_nat\_gateway | Use one NAT gateway instead of one per availability zone. Cheaper, but if its zone fails, no node can reach the internet | `bool` | `false` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| intra\_subnet\_ids | Subnets without internet access, for the network interfaces of the EKS control plane |
| private\_subnet\_ids | Subnets for nodes and pods |
| public\_subnet\_ids | Subnets for internet-facing load balancers |
| vpc\_id | ID of the VPC |
<!-- END_TF_DOCS -->
