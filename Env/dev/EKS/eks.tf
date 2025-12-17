

# creating an EKS control plane. It defines who is allowed to run the EKS service,
#  what permissions it has, and how the cluster API is exposed


resource "aws_iam_role" "eks" { #The identity AWS EKS uses to create and manage the Kubernetes control plane
  name = "${var.env}-${var.eks_cluster_name}-eks-cluster"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Principal = {                            #Only the EKS service is allowed to assume this role
          Service = "eks.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eks" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks.name
}

resource "aws_eks_cluster" "eks" { #This creates the EKS control plane:Kubernetes API serveretcdController manager
  name     = "${var.env}-${var.eks_cluster_name}"
  version  = var.eks_version
  role_arn = aws_iam_role.eks.arn

  vpc_config {
    endpoint_private_access = false
    endpoint_public_access  = true

    subnet_ids = data.terraform_remote_state.vpc.outputs.private_subet_ids #Use the private subnet IDs that were created by another Terraform project (the VPC) and stored in its remote state
  }

  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }

  depends_on = [aws_iam_role_policy_attachment.eks]
}