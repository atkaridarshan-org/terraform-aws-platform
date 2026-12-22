variable "name" {
  type        = string
  description = "Name of the VPC, used as a prefix for everything in it"
}

variable "cidr" {
  type        = string
  description = "IPv4 range of the VPC. Must not overlap with networks it will be connected to"
  default     = "10.0.0.0/16"

  validation {
    condition     = can(regex("/(16|17|18)$", var.cidr)) && can(cidrsubnet(var.cidr, 8, 0))
    error_message = "cidr must be an IPv4 range between /16 and /18, or the subnets become too small for EKS."
  }
}

variable "single_nat_gateway" {
  type        = bool
  description = "Use one NAT gateway instead of one per availability zone. Cheaper, but if its zone fails, no node can reach the internet"
  default     = false
}
