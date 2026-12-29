variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "source_bucket_name" {
  description = "Globally unique source bucket name"
  type        = string
}

variable "target_bucket_name" {
  description = "Globally unique target bucket name"
  type        = string
}

variable "source_prefix" {
  description = "Only trigger for keys beginning with this prefix; empty means all keys"
  type        = string
  default     = "incoming/"
}

variable "source_suffix" {
  description = "Only trigger for keys ending with this suffix; empty means all keys"
  type        = string
  default     = ".csv"
}
variable "gold_bucket_name" {
  description = "Existing Databricks Gold S3 bucket"
  type        = string
}
