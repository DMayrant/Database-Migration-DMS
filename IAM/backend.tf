terraform {
  backend "s3" {
    bucket       = "migration-dms-tfstate-2026"
    key          = "dms-shared-services/iam/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}