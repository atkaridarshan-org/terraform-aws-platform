variable "name" {
  type        = string
  description = "Platform name. Repositories are called <name>/<image> and roles <name>-push-<image>"
}

variable "images" {
  type        = map(string)
  description = "Image name => how GitHub identifies the repo that may push it, for example repo:my-org/my-service. The README says how to look it up"

  # The value goes into a trust policy, where a wildcard would let other repos push.
  validation {
    condition     = alltrue([for repo in values(var.images) : can(regex("^repo:[^/:*?$]+/[^/:*?$]+$", repo))])
    error_message = "Each value must look like repo:<owner>/<repo>, without wildcards."
  }
}

variable "create_github_oidc_provider" {
  type        = bool
  description = "Create the account's identity provider for GitHub Actions. Set to false if the account already has one"
  default     = true
}

variable "permissions_boundary_arn" {
  type        = string
  description = "Permissions boundary for every role. Only needed if your AWS account requires one"
  default     = null
}
