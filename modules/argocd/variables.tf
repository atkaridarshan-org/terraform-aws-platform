variable "domain" {
  type        = string
  description = "Platform domain; Argo CD expects to be served at argocd.<domain>"
}

variable "gitops_repo_url" {
  type        = string
  description = "Git repo that describes everything else in the cluster, for example https://github.com/my-org/platform-gitops.git"
}

variable "gitops_path" {
  type        = string
  description = "Folder in the GitOps repo that holds the first Applications"
  default     = "bootstrap"
}

variable "gitops_revision" {
  type        = string
  description = "Branch, tag or commit of the GitOps repo to follow"
  default     = "main"
}

variable "extra_values" {
  type        = list(string)
  description = "More values for the argo-cd chart, as YAML documents. Later ones win"
  default     = []
}
