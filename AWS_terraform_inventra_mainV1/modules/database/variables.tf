variable "name_prefix" {
  type        = string
  description = "Prefix for resource names"
}

variable "db_subnet_group_name" {
  type        = string
  description = "DB subnet group name for RDS"
}

variable "sg_rds_id" {
  type        = string
  description = "Security Group ID for RDS"
}

variable "db_name" {
  type        = string
  description = "Database name"
}

variable "db_username" {
  type        = string
  description = "Database master username"
}

variable "db_password" {
  type        = string
  description = "Database master password"
  sensitive   = true
}

variable "db_instance_class" {
  type        = string
  description = "Instance class for RDS"
}
