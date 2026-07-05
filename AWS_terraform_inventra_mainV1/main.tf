# ─────────────────────────────────────────────────────────────────────
# main.tf — Point d'entrée racine du projet Inventra
#
# Orchestre l'ensemble de l'infrastructure : les outputs de chaque module
# alimentent les inputs du module suivant.
#
# Ordre d'exécution : networking → security → database → compute → monitoring
# ─────────────────────────────────────────────────────────────────────

# Sources de données communes : compte AWS, zones de disponibilité et AMI
data "aws_caller_identity" "current" {}
data "aws_availability_zones" "available" { state = "available" }

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

# Module réseau : VPC, sous-réseaux publics/privés et groupe de sous-réseaux RDS
module "networking" {
  source               = "./modules/networking"
  name_prefix          = var.project_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = data.aws_availability_zones.available.names
}

# Module sécurité : groupes de sécurité et rôle IAM des instances EC2
module "security" {
  source           = "./modules/security"
  name_prefix      = var.project_name
  vpc_id           = module.networking.vpc_id
  allowed_ssh_cidr = var.allowed_ssh_cidr
}

# Module base de données : instance RDS PostgreSQL et paramètre SSM
module "database" {
  source               = "./modules/database"
  name_prefix          = var.project_name
  db_subnet_group_name = module.networking.db_subnet_group_name
  sg_rds_id            = module.security.sg_rds_id
  db_name              = var.db_name
  db_username          = var.db_username
  db_password          = var.db_password
  db_instance_class    = var.db_instance_class
}

# Module calcul : instances EC2 frontend et backend
module "compute" {
  source                 = "./modules/compute"
  name_prefix            = var.project_name
  aws_region             = var.aws_region
  ami_id                 = data.aws_ami.al2023.id
  instance_type_frontend = var.instance_type_frontend
  instance_type_backend  = var.instance_type_backend
  key_pair_name          = var.key_pair_name
  subnet_id_frontend     = module.networking.public_subnet_ids[0]
  subnet_id_backend      = module.networking.public_subnet_ids[1]
  sg_frontend_id         = module.security.sg_frontend_id
  sg_backend_id          = module.security.sg_backend_id
  instance_profile_name  = module.security.ec2_instance_profile_name
  db_ssm_path            = module.database.db_connection_ssm_path
}

# Module supervision : alarmes CloudWatch, notifications SNS et logs
module "monitoring" {
  source               = "./modules/monitoring"
  name_prefix          = var.project_name
  alert_email          = var.alert_email
  backend_instance_id  = module.compute.backend_instance_id
  frontend_instance_id = module.compute.frontend_instance_id
  db_identifier        = module.database.db_identifier
}
