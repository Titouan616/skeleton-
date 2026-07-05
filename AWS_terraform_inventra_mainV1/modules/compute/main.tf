resource "aws_instance" "backend" {
  ami                  = var.ami_id
  instance_type        = var.instance_type_backend
  subnet_id            = var.subnet_id_backend
  vpc_security_group_ids = [var.sg_backend_id]
  key_name             = var.key_pair_name
  iam_instance_profile = var.instance_profile_name

  user_data = templatefile("${path.module}/user_data_backend.sh.tpl", {
    db_ssm_path  = var.db_ssm_path
    aws_region   = var.aws_region
    app_py       = base64gzip(file("${path.root}/inventra-app/inventra/backend/app.py"))
    models_py    = base64gzip(file("${path.root}/inventra-app/inventra/backend/models.py"))
  })

  tags = {
    Name    = "${var.name_prefix}-backend"
    Project = var.name_prefix
  }
}

resource "aws_instance" "frontend" {
  ami                  = var.ami_id
  instance_type        = var.instance_type_frontend
  subnet_id            = var.subnet_id_frontend
  vpc_security_group_ids = [var.sg_frontend_id]
  key_name             = var.key_pair_name

  user_data = templatefile("${path.module}/user_data_frontend.sh.tpl", {
    backend_private_ip = aws_instance.backend.private_ip
    index_html         = base64gzip(file("${path.root}/inventra-app/inventra/frontend/index.html"))
    style_css          = base64gzip(file("${path.root}/inventra-app/inventra/frontend/style.css"))
    app_js             = base64gzip(file("${path.root}/inventra-app/inventra/frontend/app.js"))
  })

  tags = {
    Name    = "${var.name_prefix}-frontend"
    Project = var.name_prefix
  }
}
