provider "aws" {
  region = "eu-west-2"

  default_tags {
    tags = {
      Project     = "DMS-Cloud-Migration"
      Environment = "Lab"
      ManagedBy   = "Terraform"
      Region      = "London"
    }
  }
}