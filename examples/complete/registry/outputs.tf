output "repository_urls" {
  description = "Image name => address to push to and pull from"
  value       = module.registry.repository_urls
}

output "push_role_arns" {
  description = "Image name => role for the GitHub Actions workflow that pushes it"
  value       = module.registry.push_role_arns
}
