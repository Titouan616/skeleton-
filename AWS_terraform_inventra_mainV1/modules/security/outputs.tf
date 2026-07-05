output "sg_frontend_id" {
  value = aws_security_group.frontend.id
}

output "sg_backend_id" {
  value = aws_security_group.backend.id
}

output "sg_rds_id" {
  value = aws_security_group.rds.id
}

output "ec2_instance_profile_name" {
  value = aws_iam_instance_profile.ec2_profile.name
}
