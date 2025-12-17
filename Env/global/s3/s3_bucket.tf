resource "aws_s3_bucket" "terraform_state" {
  bucket = var.bucket

  lifecycle {
    prevent_destroy = false  # in prod preferafe to sset true 
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"               #Enables object versioning on the bucket Every update to terraform.tfstate creates a new version
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default { #Automatically encrypts all objects stored in the bucket Uses AWS-managed encryption (SSE-S3 / AES256)
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {  #This guarantees the bucket can never be public.
  bucket                  = aws_s3_bucket.terraform_state.id
  block_public_acls       = true #Prevents public ACLs
  block_public_policy     = true #Blocks public bucket policies
  ignore_public_acls      = true #Ignores any public ACLs
  restrict_public_buckets = true #Prevents public access even if policy exists
}