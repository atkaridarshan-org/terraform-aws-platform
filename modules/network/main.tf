data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  # leaves out local zones
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, 2)
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "6.9.0"

  name = var.name
  cidr = var.cidr
  azs  = local.azs

  # Sizes for a /16
  private_subnets = [for i, _ in local.azs : cidrsubnet(var.cidr, 4, i)]      # /20, nodes and pods
  public_subnets  = [for i, _ in local.azs : cidrsubnet(var.cidr, 8, i + 48)] # /24, load balancer and NAT
  intra_subnets   = [for i, _ in local.azs : cidrsubnet(var.cidr, 8, i + 52)] # /24, control plane network interfaces, no internet route

  enable_nat_gateway     = true
  single_nat_gateway     = var.single_nat_gateway
  one_nat_gateway_per_az = !var.single_nat_gateway

  # The load balancer controller finds its subnets by these tags.
  public_subnet_tags  = { "kubernetes.io/role/elb" = 1 }
  private_subnet_tags = { "kubernetes.io/role/internal-elb" = 1 }
}

# Free, and keeps S3 traffic, which includes the layers of every ECR image, off the NAT gateway.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = module.vpc.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = module.vpc.private_route_table_ids

  tags = { Name = "${var.name}-s3" }
}
