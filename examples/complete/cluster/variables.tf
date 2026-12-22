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

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version of the cluster"
}

variable "single_nat_gateway" {
  type        = bool
  description = "One NAT gateway instead of one per availability zone"
}

variable "api_allowed_cidrs" {
  type        = list(string)
  description = "Networks that may reach the public Kubernetes API endpoint"
}

variable "admin_principal_arns" {
  type        = map(string)
  description = "Name => IAM role or user that becomes a cluster admin, including the one that runs Terraform"
}

variable "hosted_zone" {
  type        = string
  description = "Existing public Route 53 zone that the domain belongs to"
}

variable "domain" {
  type        = string
  description = "Domain the platform owns inside the zone; every app gets <app>.<domain>"
}

variable "registry_arn" {
  type        = string
  description = "Image repositories this cluster reads, without the image name. Leave it out if this environment has the registry itself"
  default     = null
}

variable "tags" {
  type        = map(string)
  description = "Tags for every resource"
  default     = {}
}
