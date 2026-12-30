terraform {
  backend "s3" {
    bucket       = "terraform-rifnaa-cicd-artifact"
    key          = "dynamodb-etl/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = true
  }
}