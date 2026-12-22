variable "name" {
  type        = string
  description = "Cluster name, used as a prefix for every role"
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version, for example 1.36. Raise it one minor version at a time"
}

variable "vpc_id" {
  type        = string
  description = "VPC to create the cluster in"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "Subnets for nodes and pods, in at least two availability zones and with outbound internet access"
}

variable "control_plane_subnet_ids" {
  type        = list(string)
  description = "Subnets for the network interfaces of the control plane, in at least two availability zones"
}

variable "api_allowed_cidrs" {
  type        = list(string)
  description = "Networks that may reach the public Kubernetes API endpoint, for example your IP address as a /32"

  validation {
    condition     = length(var.api_allowed_cidrs) > 0 && alltrue([for cidr in var.api_allowed_cidrs : can(cidrhost(cidr, 0)) && !endswith(cidr, "/0")])
    error_message = "Set at least one valid CIDR, and never one that covers the whole internet."
  }
}

variable "admin_principal_arns" {
  type        = map(string)
  description = "Name => IAM role or user that becomes a cluster admin. Include the one that runs Terraform, because installing Argo CD needs it. Renaming an entry removes and recreates that access"

  validation {
    condition     = length(var.admin_principal_arns) > 0 && alltrue([for arn in values(var.admin_principal_arns) : can(regex("^arn:aws:iam::[0-9]{12}:(role|user)/", arn))])
    error_message = "Set at least one IAM role or user ARN. For a session (arn:aws:sts::...:assumed-role/...), use the ARN of its role."
  }
}

variable "node_instance_types" {
  type        = list(string)
  description = "Instance types for the nodes, x86 only. The type also limits how many pods fit on a node"
  default     = ["t3a.large"]
}

variable "node_count" {
  type = object({
    min     = number
    initial = number
    max     = number
  })
  description = "Number of nodes. initial is only used at creation; afterwards the cluster autoscaler chooses between min and max"
  default = {
    min     = 2
    initial = 3
    max     = 5
  }
}

variable "hosted_zone" {
  type        = string
  description = "Existing public Route 53 zone that the domain belongs to"
}

variable "domain" {
  type        = string
  description = "Domain the platform owns inside the zone; every app gets <app>.<domain>"

  validation {
    condition     = var.domain == var.hosted_zone || endswith(var.domain, ".${var.hosted_zone}")
    error_message = "domain must be the hosted zone or a name inside it."
  }
}

variable "permissions_boundary_arn" {
  type        = string
  description = "Permissions boundary for every role. Only needed if your AWS account requires one"
  default     = null
}
