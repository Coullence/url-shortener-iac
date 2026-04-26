module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "${var.cluster_name}-${var.region}"
  cluster_version = "1.35"

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  enable_irsa = true

  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = true

  cluster_enabled_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler"
  ]

  eks_managed_node_groups = {
    default = {
      instance_types = ["t3.medium"]

      min_size     = 2
      desired_size = 2
      max_size     = 5

      labels = {
        role = "worker"
        env  = var.environment
      }

      tags = {
        Name        = "eks-worker-node"
        Environment = var.environment
      }
    }
  }

  tags = {
    Environment = var.environment
  }
}



