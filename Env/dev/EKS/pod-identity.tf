resource "aws_eks_addon" "pod_identity" {
  cluster_name  = aws_eks_cluster.eks.name
  addon_name    = "eks-pod-identity-agent"
  addon_version = "v1.3.8-eksbuild.2"
}

# #This resource installs AWS’s official Pod Identity agent into your EKS cluster, which enables
#  pods to assume IAM roles securely without using node IAM roles or IRSA annotation

# Traditionally, pods accessed AWS in two ways:

# Node IAM Role ❌

# Every pod on the node shares the same permissions

# Over-privileged, not secure

# IRSA (IAM Roles for Service Accounts) ⚠️

# Secure, but complex

# Requires annotations, OIDC, service accounts, trust policies

# EKS Pod Identity is AWS’s newer, simpler, and safer solution.

# It lets each pod get its own IAM role automatically, without touching node roles or complicated annotations.