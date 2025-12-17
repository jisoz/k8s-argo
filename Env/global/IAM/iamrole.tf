locals { #reusable computed values
  github_subs =  "repo:${var.github_repository}:ref:refs/heads/*" #This matches the OIDC sub claim issued by GitHub.
  ecr_repos   =  "arn:aws:ecr:${var.region}:${data.aws_caller_identity.current.account_id}:repository/${lower(var.github_repository)}"
}

module "iam_policy" { #IAM policy for GitHub Actions to interact with ECR
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name = "github-actions"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["ecr:GetAuthorizationToken"] # allow docker login to ECR
        Resource = ["*"]
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:BatchGetImage",
          "ecr:BatchCheckLayerAvailability",
          "ecr:CompleteLayerUpload",
          "ecr:GetDownloadUrlForLayer",   # for pulling images /pushing 
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart"
        ]
        Resource = local.ecr_repos #ONLY the specific ECR repo
      },
    ]
  })
}

module "iam_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.2.1"

  name = "github-actions"

  use_name_prefix = false

  trust_policy_permissions = {
    TrustRoleAndServiceToAssume = {
      actions = ["sts:AssumeRoleWithWebIdentity"]  #This role can be assumed using OIDC tokens.
      principals = [{
        type        = "Federated"
        identifiers = [module.iam_oidc_provider.arn] ##Trust tokens issued by:https://token.actions.githubusercontent.com
      }]
      condition = [{
        test     = "StringEquals"
        variable = "token.actions.githubusercontent.com:aud"   #ensure toekn issued for AWS
        values   = ["sts.amazonaws.com"]
        },
        {
          test     = "StringLike"
          variable = "token.actions.githubusercontent.com:sub"  # Only jisoz/simple-go-app-argo | Any branch | No other repos | no forks | no random github user 
          values   = [local.github_subs]
        }
      ]
    }
  }

  policies = {
    ECRReadWrite = module.iam_policy.arn #Attach policy to role (WHAT it can do)
  }
}