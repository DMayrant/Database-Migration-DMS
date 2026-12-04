#####################################
# Virginia Remote State
#####################################

data "terraform_remote_state" "virginia" {
  backend = "s3"

  config = {
    bucket = "migration-dms-tfstate-2026"
    key    = "DMS-Migration/us-east-1/terraform.tfstate"
    region = "us-east-1"
  }
}

#####################################
# London Remote State
#####################################

data "terraform_remote_state" "london" {
  backend = "s3"

  config = {
    bucket = "migration-dms-tfstate-2026"
    key    = "DMS-Migration/eu-west-2/terraform.tfstate"
    region = "us-east-1" 
  }
}