variable "region" {
  type        = string
  description = "AWS region to work in"
}

variable "account_id" {
  type        = string
  description = "AWS account to work in; Terraform refuses to run against any other"
}

variable "name" {
  type        = string
  description = "Platform and cluster name, used as a prefix for every resource"
}

variable "images" {
  type        = map(string)
  description = "Image name => how GitHub identifies the repo that may push it"
}

variable "pull_account_ids" {
  type        = list(string)
  description = "Other AWS accounts whose clusters may pull these images"
  default     = []
}

variable "create_github_oidc_provider" {
  type        = bool
  description = "Set to false if the account already has an identity provider for GitHub Actions"
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Tags for every resource"
  default     = {}
}
