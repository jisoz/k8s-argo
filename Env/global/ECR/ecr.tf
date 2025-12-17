module "ecr" {
  source  = "terraform-aws-modules/ecr/aws"
  version = "3.1.0"

  

   repository_name = lower(var.github_repository)

  repository_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Keep last 30 images", #This sets automatic image cleanup.
        selection = {
          tagStatus = "tagged", # Only images that are tagged
          tagPatternList : ["v"] # Only tags that start with 'v' (e.g., v1.0, v2.1)
          countType   = "imageCountMoreThan", 
          countNumber = 30 #Keep only the latest 30 , Delete anything older
        },
        action = {
          type = "expire" # AWS will automatically delete images
        }
      }
    ]
  })
}