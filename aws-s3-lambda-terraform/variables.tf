variable "aws_region" {
  description = "AWS region for application resources"
  type        = string
  default     = "eu-west-2"
}

variable "project_name" {
  description = "Project identifier used in resource names"
  type        = string
  default     = "s3-file-transfer"
}

variable "environment" {
  description = "Deployment environment tag"
  type        = string
  default     = "dev"
}

variable "github_owner" {
  description = "GitHub username or organization"
  type        = string
  default     = "rifnaa"
}

variable "github_repository" {
  description = "GitHub repository name"
  type        = string
  default     = "cicd-aws-terraform-github-action"
}

variable "github_branch" {
  description = "Branch allowed to deploy through OIDC"
  type        = string
  default     = "main"
}

variable "source_bucket_name" {
  description = "Globally unique source S3 bucket name"
  type        = string
  default     = "rifnaa-s3-source-buck"
}

variable "target_bucket_name" {
  description = "Globally unique target S3 bucket name; must differ from source"
  type        = string
  default     = "rifnaa-s3-target-buck"
}

variable "source_prefix" {
  description = "Optional S3 event key prefix filter"
  type        = string
  default     = "incoming/"
}

variable "source_suffix" {
  description = "Optional S3 event key suffix filter"
  type        = string
  default     = ".csv"
}
variable "gold_bucket_name" {
  description = "Existing Databricks Gold S3 bucket"
  type        = string
  default     = "rifnaa-databricks-gold-data"
}
