resource "aws_s3_bucket" "silver" {
  bucket = "rifnaa-databricks-silver-data"

  tags = {
    Project     = "databricks-free-cicd"
    Environment = "dev"
    Layer       = "silver"
    ManagedBy   = "terraform"
  }
}

resource "aws_s3_bucket_public_access_block" "silver" {
  bucket = aws_s3_bucket.silver.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "silver" {
  bucket = aws_s3_bucket.silver.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}