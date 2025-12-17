region = "us-east-2"

bucket = "jadissa-bucket"
github_repository = "jisoz/simple-go-app-argo"  #will later be used in IAM trust policies for OIDC.

# Centralized configuration values
# Loaded at runtime using:

# terraform apply -var-file=global.tfvars