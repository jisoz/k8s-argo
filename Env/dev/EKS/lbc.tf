# nstalling and securely authorizing the AWS Load Balancer Controller (ALB/NLB controller) in EKS using Pod Identity.
# In real-world terms: this is what allows Kubernetes Ingress/Service objects to automatically create AWS ALBs/NLBs


data "aws_iam_policy_document" "aws_lbc" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    } #Allow EKS pods to assume this IAM role.

    actions = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]
  }
}

resource "aws_iam_role" "aws_lbc" {
  name               = "${aws_eks_cluster.eks.name}-aws-lbc"
  assume_role_policy = data.aws_iam_policy_document.aws_lbc.json  #The AWS identity used by the AWS Load Balancer Controller pod.
}

resource "aws_iam_policy" "aws_lbc" {
  policy = file("./iam/AWSLoadBalancerController.json") #// That JSON file typically allows: Create / delete ALBs & NLBs Manage listeners/ Manage target groups Modify security groups Tag AWS resources
  name   = "AWSLoadBalancerController"
}

resource "aws_iam_role_policy_attachment" "aws_lbc" {
  policy_arn = aws_iam_policy.aws_lbc.arn
  role       = aws_iam_role.aws_lbc.name
}

resource "aws_eks_pod_identity_association" "aws_lbc" { #“Any pod running as service accountkube-system/aws-load-balancer-controllergets this IAM role.
  cluster_name    = aws_eks_cluster.eks.name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = aws_iam_role.aws_lbc.arn
}

resource "helm_release" "aws_lbc" {
  name = "aws-load-balancer-controller"

  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"
  version    = "1.13.4"

  set = [
    {
      name  = "clusterName"
      value = aws_eks_cluster.eks.name
      }, {
      name  = "serviceAccount.name"
      value = "aws-load-balancer-controller"
      }, {
      name  = "replicaCount"
      value = 1
      }, {
      name  = "resources.requests.cpu"
      value = "100m"
      }, {
      name  = "resources.requests.memory"
      value = "128Mi"
      }, {
      name  = "resources.limits.cpu"
      value = "100m"
      }, {
      name  = "resources.limits.memory"
      value = "128Mi"
      }, {
      name  = "vpcId"
      value = data.terraform_remote_state.vpc.outputs.vpc_id
  }]

  depends_on = [aws_eks_node_group.general]
}