output "repository_urls" {
  description = "Image name => address to push to and pull from"
  value       = { for image, repository in aws_ecr_repository.this : image => repository.repository_url }
}

output "push_role_arns" {
  description = "Image name => role for the GitHub Actions workflow that pushes it"
  value       = { for image, role in aws_iam_role.push : image => role.arn }
}
