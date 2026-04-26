provider "aws" {
  region = var.region
}

module "vpc" {
  source = "../../modules/vpc"

  region       = var.region
  vpc_cidr     = var.vpc_cidr
  cluster_name = var.cluster_name
  environment  = var.environment
}

module "eks" {
  source = "../../modules/eks"

  region       = var.region
  cluster_name = var.cluster_name
  environment  = var.environment

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets
}

module "ecr" {
  source = "../../modules/ecr"

  repository_name = "integrity-ecr"
  environment     = var.environment
}



# RDS Global Cluster
resource "aws_db_subnet_group" "db" {
  name       = "${var.cluster_name}-db-subnet"
  subnet_ids = module.vpc.private_subnets

  tags = {
    Name        = "${var.cluster_name}-db-subnet"
    Environment = var.environment
  }
}

resource "aws_security_group" "db" {
  name   = "${var.cluster_name}-db-sg"
  vpc_id = module.vpc.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"

    # Allow from EKS nodes
    security_groups = [module.eks.node_security_group_id]
  }

  tags = {
    Environment = var.environment
  }
}

resource "aws_rds_cluster" "secondary" {
  cluster_identifier = "${var.cluster_name}-secondary"

  engine         = "aurora-postgresql"
  engine_version = "15.4"

  global_cluster_identifier = "url-shortener-global-db"

  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.db.id]
}

resource "aws_rds_cluster_instance" "secondary" {
  count              = 2
  identifier         = "${var.cluster_name}-secondary-${count.index}"
  cluster_identifier = aws_rds_cluster.secondary.id

  instance_class = "db.r6g.large"

  engine         = "aurora-postgresql"
  engine_version = "15.4"
}

# ALB Controller
module "alb_controller" {
  source  = "terraform-aws-modules/eks/aws//modules/aws-load-balancer-controller"
  version = "~> 20.0"

  cluster_name = module.eks.cluster_name
  vpc_id       = module.vpc.vpc_id
}