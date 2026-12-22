output "configure_kubectl" {
  description = "Command that points kubectl at the cluster"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.cluster.cluster_name}"
}

# The rest are inputs for the GitOps repo.

output "vpc_id" {
  description = "VPC for the load balancer controller"
  value       = module.network.vpc_id
}

output "certificate_arn" {
  description = "Certificate for the load balancer"
  value       = module.cluster.certificate_arn
}

output "role_arns" {
  description = "Service account => value of its eks.amazonaws.com/role-arn annotation"
  value = merge(module.cluster.role_arns, {
    kargo-controller             = module.registry_reader_role["kargo"].arn
    kyverno-admission-controller = module.registry_reader_role["kyverno"].arn
    my-service-backup            = module.my_service_backup_role.arn
  })
}
