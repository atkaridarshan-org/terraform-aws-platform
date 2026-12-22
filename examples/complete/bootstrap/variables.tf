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

variable "tags" {
  type        = map(string)
  description = "Tags for every resource"
  default     = {}
}
