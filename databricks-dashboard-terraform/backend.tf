terraform {
  backend "s3" {
    bucket  = "terraform-rifnaa-cicd-artifact"
    key     = "terraform-state/databricks-dashboard/terraform.tfstate"
    region  = "eu-west-2"
    encrypt = true
  }
}