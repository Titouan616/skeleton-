output "vpc_id" {
  value = module.networking.vpc_id
}

output "public_subnet_ids" {
  value = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.networking.private_subnet_ids
}

output "db_subnet_group_name" {
  value = module.networking.db_subnet_group_name
}

output "sg_frontend_id" {
  value = module.security.sg_frontend_id
}

output "sg_backend_id" {
  value = module.security.sg_backend_id
}

output "sg_rds_id" {
  value = module.security.sg_rds_id
}

output "ec2_instance_profile_name" {
  value = module.security.ec2_instance_profile_name
}

output "db_endpoint" {
  value = module.database.db_endpoint
}

output "db_port" {
  value = module.database.db_port
}

output "db_name" {
  value = module.database.db_name
}

output "db_connection_ssm_path" {
  value = module.database.db_connection_ssm_path
}

output "frontend_public_ip" {
  value = module.compute.frontend_public_ip
}

output "backend_private_ip" {
  value = module.compute.backend_private_ip
}

output "frontend_url" {
  value = module.compute.frontend_url
}

output "sns_topic_arn" {
  value = module.monitoring.sns_topic_arn
}

output "log_group_name" {
  value = module.monitoring.log_group_name
}
