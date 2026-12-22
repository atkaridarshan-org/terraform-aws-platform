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

variable "domain" {
  type        = string
  description = "Platform domain; Argo CD is served at argocd.<domain>"
}

variable "gitops_repo_url" {
  type        = string
  description = "Git repo that describes everything else in the cluster"
}
