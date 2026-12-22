variable "name" {
  type        = string
  description = "Name of the IAM role, and of its inline policy"
}

variable "oidc_provider_arn" {
  type        = string
  description = "ARN of the cluster's IAM OIDC provider, an output of the cluster module"
}

variable "namespace" {
  type        = string
  description = "Kubernetes namespace of the service account"
}

variable "service_account" {
  type        = string
  description = "Name of the only service account that may use the role"
}

variable "policy_json" {
  type        = string
  description = "Inline policy document. Leave out when managed_policy_arn is used"
  default     = null
}

variable "managed_policy_arn" {
  type        = string
  description = "AWS managed policy to attach. Leave out when policy_json is used"
  default     = null
}

variable "permissions_boundary_arn" {
  type        = string
  description = "Permissions boundary for the role. Only needed if your AWS account requires one"
  default     = null
}
