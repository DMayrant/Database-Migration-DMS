terraform {
  backend "s3" {
    bucket       = "migration-dms-tfstate-2026"
    key          = "DMS-Migration/eu-west-2/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
} 