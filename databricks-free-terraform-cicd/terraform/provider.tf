terraform {
  required_version = ">= 1.5.0"

  required_providers {
    databricks = {
      source  = "databricks/databricks"
      version = "~> 1.100"
    }
  }
}

provider "databricks" {
  host    = "https://dbc-b9a5ea02-764a.cloud.databricks.com"
  profile = "databricks-free-aws"
}