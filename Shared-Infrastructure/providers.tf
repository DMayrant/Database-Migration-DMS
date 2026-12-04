provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      Project   = "DMS-Cloud-Migration"
      ManagedBy = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "london"
  region = "eu-west-2"

  default_tags {
    tags = {
      Project   = "DMS-Cloud-Migration"
      ManagedBy = "Terraform"
    }
  }
}