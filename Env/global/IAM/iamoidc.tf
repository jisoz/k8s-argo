module "iam_oidc_provider" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-oidc-provider"
  version = "6.2.1"

  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

#“This module provisions an IAM OpenID Connect provider that allows GitHub Actions to authenticate with AWS using short-lived STS credentials instead of long-lived access keys.