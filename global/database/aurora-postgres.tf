provider "aws" {
  region = "us-east-1"
}

resource "aws_rds_cluster" "aurora" {
  cluster_identifier      = "url-shortener-cluster"
  engine                  = "aurora-postgresql"
  engine_version          = "17.9"
  database_name           = "urlshortener"
  master_username         = "collins"
  master_password         = var.db_password

  vpc_security_group_ids  = [aws_security_group.db.id]
  db_subnet_group_name    = aws_db_subnet_group.this.name

  backup_retention_period = 7
  preferred_backup_window = "03:00-04:00"

  skip_final_snapshot     = true
  storage_encrypted       = true
  
}

resource "aws_rds_cluster_instance" "writer" {
  identifier          = "aurora-writer"
  cluster_identifier  = aws_rds_cluster.aurora.id
  instance_class      = "db.r6g.large"
  engine              = aws_rds_cluster.aurora.engine
  engine_version      = aws_rds_cluster.aurora.engine_version
}

# VPC Subnet Group
resource "aws_db_subnet_group" "this" {
  name       = "aurora-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "aurora-subnet-group"
  }
}


# SG
resource "aws_security_group" "db" {
  name        = "aurora-db-sg"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.eks_security_group_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

