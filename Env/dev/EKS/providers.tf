provider "aws" {
  region = var.region
}

provider "kubectl" {  #This provider lets Terraform talk directly to the Kubernetes API of your EKS cluster, the same way kubectl does.
  host                   = data.aws_eks_cluster.eks.endpoint #the EKS API server endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks.certificate_authority[0].data)#verifies the cluster’s identity (TLS trust)
  token                  = data.aws_eks_cluster_auth.eks.token #a short-lived auth token from AWS (IAM → EKS)
  load_config_file       = false #do not rely on ~/.kube/config; everything is explicit and CI-friendly
}

provider "helm" { #Terraform install and manage Helm charts inside the same EKS cluster
  kubernetes = {
    host                   = data.aws_eks_cluster.eks.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.eks.token
  }
}

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "~> 1.19"
    }
  }
}