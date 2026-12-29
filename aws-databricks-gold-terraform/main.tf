resource "aws_s3_bucket" "gold" {
  bucket = "rifnaa-databricks-gold-data"

  tags = {
    Project     = "databricks-free-cicd"
    Environment = "dev"
    Layer       = "gold"
    ManagedBy   = "terraform"
  }
}

resource "aws_s3_bucket_public_access_block" "gold" {
  bucket = aws_s3_bucket.gold.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "gold" {
  bucket = aws_s3_bucket.gold.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}