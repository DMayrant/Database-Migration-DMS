provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project     = "DMS-Cloud-Migration"
      Environment = "Lab"
      ManagedBy   = "Terraform"
      Region      = "Virginia"
    }
  }
}