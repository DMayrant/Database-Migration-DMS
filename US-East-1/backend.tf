terraform {
  backend "s3" {
    bucket       = "migration-dms-tfstate-2026"
    key          = "DMS-Migration/us-east-1/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}