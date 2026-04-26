# ############################################
# # IAM POLICY
# ############################################
# resource "aws_iam_policy" "alb_controller" {
#   name   = "${var.cluster_name}-alb-controller"
#   policy = file("${path.module}/alb_iam_policy.json")
# }

# ############################################
# # IAM ROLE (IRSA)
# ############################################
# resource "aws_iam_role" "alb" {
#   name = "${var.cluster_name}-alb-controller"

#   assume_role_policy = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Allow"
#         Principal = {
#           Federated = var.oidc_provider
#         }
#         Action = "sts:AssumeRoleWithWebIdentity"
#         Condition = {
#           StringEquals = {
#             "${replace(var.oidc_provider, "https://", "")}:sub" = "system:serviceaccount:kube-system:aws-load-balancer-controller"
#           }
#         }
#       }
#     ]
#   })
# }

# resource "aws_iam_role_policy_attachment" "alb_attach" {
#   role       = aws_iam_role.alb.name
#   policy_arn = aws_iam_policy.alb_controller.arn
# }

# ############################################
# # HELM PROVIDER (IMPORTANT - HERE, NOT ELSEWHERE)
# ############################################
# provider "helm" {
#   kubernetes= {
#     host                   = data.aws_eks_cluster.cluster.endpoint
#     cluster_ca_certificate = base64decode(data.aws_eks_cluster.cluster.certificate_authority[0].data)

#     exec {
#       api_version = "client.authentication.k8s.io/v1beta1"
#       command     = "aws"
#       args = [
#         "eks", "get-token",
#         "--cluster-name", var.cluster_name,
#         "--region", var.region
#       ]
#     }
#   }
# }

# ############################################
# # DATA SOURCE (TO FIX YOUR EARLIER ERROR)
# ############################################
# data "aws_eks_cluster" "cluster" {
#   name = var.cluster_name
# }

# ############################################
# # SERVICE ACCOUNT
# ############################################
# resource "kubernetes_service_account" "alb" {
#   metadata {
#     name      = "aws-load-balancer-controller"
#     namespace = "kube-system"

#     annotations = {
#       "eks.amazonaws.com/role-arn" = aws_iam_role.alb.arn
#     }
#   }
# }

# ############################################
# # HELM INSTALL
# ############################################
# resource "helm_release" "alb_controller" {
#   name       = "aws-load-balancer-controller"
#   repository = "https://aws.github.io/eks-charts"
#   chart      = "aws-load-balancer-controller"
#   namespace  = "kube-system"

#   depends_on = [kubernetes_service_account.alb]

#   set {
#     name  = "clusterName"
#     value = var.cluster_name
#   }

#   set {
#     name  = "region"
#     value = var.region
#   }

#   set {
#     name  = "vpcId"
#     value = var.vpc_id
#   }

#   set {
#     name  = "serviceAccount.create"
#     value = "false"
#   }

#   set {
#     name  = "serviceAccount.name"
#     value = "aws-load-balancer-controller"
#   }
# }