variable "name_prefix" {
  type        = string
  description = "Prefix for resource names"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where security groups will be created"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR allowed to connect via SSH"
}
