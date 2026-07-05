resource "aws_db_instance" "main" {
  identifier              = "${var.name_prefix}-rds"
  engine                  = "postgres"
  engine_version          = "15"
  instance_class          = var.db_instance_class
  allocated_storage       = 20
  db_name                 = var.db_name
  username                = var.db_username
  password                = var.db_password
  db_subnet_group_name    = var.db_subnet_group_name
  vpc_security_group_ids  = [var.sg_rds_id]
  multi_az                = false
  skip_final_snapshot     = true
  storage_encrypted       = true
  backup_retention_period = 1

  tags = {
    Name    = "${var.name_prefix}-rds"
    Project = var.name_prefix
  }
}

resource "aws_ssm_parameter" "db_url" {
  name        = "/${var.name_prefix}/db_url"
  description = "URL de connexion PostgreSQL pour Inventra"
  type        = "SecureString"
  value       = "postgresql://${var.db_username}:${var.db_password}@${aws_db_instance.main.endpoint}/${var.db_name}"

  tags = {
    Name    = "${var.name_prefix}-db-url"
    Project = var.name_prefix
  }
}
