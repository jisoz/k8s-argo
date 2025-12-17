terraform {
  backend "s3" {
    region       = ""
    bucket       = ""
    key          = "global/s3/terraform.tfstate"
    use_lockfile = true
    encrypt      = true
  }
}


# NOTE: The backend block is commented out because the S3 bucket does not exist yet.

#The backend block tells Terraform where to store and read its state file.
