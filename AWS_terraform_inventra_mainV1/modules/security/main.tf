# Groupe de sécurité du frontend : HTTP/HTTPS ouverts, SSH limité à l'IP autorisée
resource "aws_security_group" "frontend" {
  name        = "${var.name_prefix}-sg-frontend"
  description = "Allow HTTP/HTTPS from anywhere and SSH from allowed IP"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.name_prefix}-sg-frontend"
    Project = var.name_prefix
  }
}

# Groupe de sécurité du backend : port 5000 depuis le frontend, SSH limité à l'IP autorisée
resource "aws_security_group" "backend" {
  name        = "${var.name_prefix}-sg-backend"
  description = "Allow port 5000 from frontend SG and SSH from allowed IP"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 5000
    to_port         = 5000
    protocol        = "tcp"
    security_groups = [aws_security_group.frontend.id]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.name_prefix}-sg-backend"
    Project = var.name_prefix
  }
}

# Groupe de sécurité RDS : port 5432 ouvert uniquement depuis le backend
resource "aws_security_group" "rds" {
  name        = "${var.name_prefix}-sg-rds"
  description = "Allow port 5432 from backend SG"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.backend.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.name_prefix}-sg-rds"
    Project = var.name_prefix
  }
}

# Rôle IAM des instances EC2 : accès en lecture à SSM et Secrets Manager
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2_role" {
  name               = "${var.name_prefix}-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name    = "${var.name_prefix}-ec2-role"
    Project = var.name_prefix
  }
}

data "aws_iam_policy_document" "ec2_policy" {
  statement {
    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath",
      "secretsmanager:GetSecretValue"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "ec2_policy" {
  name   = "${var.name_prefix}-ec2-policy"
  role   = aws_iam_role.ec2_role.id
  policy = data.aws_iam_policy_document.ec2_policy.json
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.name_prefix}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}
