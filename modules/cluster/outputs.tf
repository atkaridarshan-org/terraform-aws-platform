output "cluster_name" {
  description = "Name of the cluster"
  value       = module.eks.cluster_name
}

output "oidc_provider_arn" {
  description = "Input for the irsa-role module, to give your own workloads access to AWS"
  value       = module.eks.oidc_provider_arn
}

output "certificate_arn" {
  description = "Validated wildcard certificate for the load balancer"
  value       = aws_acm_certificate_validation.this.certificate_arn
}

output "role_arns" {
  description = "Service account => value of its eks.amazonaws.com/role-arn annotation"
  value = {
    aws-load-balancer-controller = module.load_balancer_controller_role.arn
    cluster-autoscaler           = module.cluster_autoscaler_role.arn
    external-dns                 = module.external_dns_role.arn
  }
}
