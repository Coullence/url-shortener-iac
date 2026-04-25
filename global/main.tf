# provider "aws" {
#   region = "us-east-2" # primary region
# }

# output "global_cluster_id" {
#   value = aws_rds_global_cluster.aurora_global.id
# }

# resource "aws_rds_global_cluster" "aurora_global" {
#   global_cluster_identifier = "url-shortener-global-db"
#   engine                    = "aurora-postgresql"
#   engine_version            = "15.4"

#   database_name = "urlshortener"
# }


# resource "aws_security_group" "db" {
#   vpc_id = module.vpc.vpc_id

#   ingress {
#     from_port   = 5432
#     to_port     = 5432
#     protocol    = "tcp"
#     security_groups = [module.eks.node_security_group_id]
#   }
# }

