terraform {
  backend "s3" {
    bucket       = "terraform-rifnaa-cicd-artifact"
    key          = "databricks-free-cicd/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}