output "db_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "db_port" {
  value = aws_db_instance.main.port
}

output "db_name" {
  value = aws_db_instance.main.db_name
}

output "db_connection_ssm_path" {
  value = aws_ssm_parameter.db_url.name
}

output "db_identifier" {
  value = aws_db_instance.main.id
}
