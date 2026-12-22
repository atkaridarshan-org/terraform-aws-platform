output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Subnets for nodes and pods"
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  description = "Subnets for internet-facing load balancers"
  value       = module.vpc.public_subnets
}

output "intra_subnet_ids" {
  description = "Subnets without internet access, for the network interfaces of the EKS control plane"
  value       = module.vpc.intra_subnets
}
