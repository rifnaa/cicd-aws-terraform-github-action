data "aws_caller_identity" "current" {}

# Existing Databricks Gold bucket
data "aws_s3_bucket" "gold" {
  bucket = var.gold_bucket_name
}

# Existing Lambda source bucket
resource "aws_s3_bucket" "source" {
  bucket = var.source_bucket_name
  lifecycle {
    prevent_destroy = true
  }
  force_destroy = false
}

# Existing Lambda target bucket
resource "aws_s3_bucket" "target" {
  bucket = var.target_bucket_name
  lifecycle {
    prevent_destroy = true
  }
  force_destroy = false
}

resource "aws_s3_bucket_versioning" "source" {
  bucket = aws_s3_bucket.source.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "target" {
  bucket = aws_s3_bucket.target.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "source" {
  bucket = aws_s3_bucket.source.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "target" {
  bucket = aws_s3_bucket.target.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "source" {
  bucket                  = aws_s3_bucket.source.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "target" {
  bucket                  = aws_s3_bucket.target.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lambda execution role
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-lambda-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "lambda.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Permissions for original source, Gold source, and target
resource "aws_iam_role_policy" "s3_access" {
  name = "${var.project_name}-s3-copy-access"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = "${aws_s3_bucket.source.arn}/*"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject"]
        Resource = "${data.aws_s3_bucket.gold.arn}/transformed/gold/*"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:PutObject"]
        Resource = "${aws_s3_bucket.target.arn}/*"
      }
    ]
  })
}

# Package existing Python Lambda
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.root}/lambda/app.py"
  output_path = "${path.root}/lambda_function.zip"
}

# Existing Lambda function
resource "aws_lambda_function" "copy_function" {
  function_name    = "${var.project_name}-copy-function"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256

  role        = aws_iam_role.lambda_role.arn
  handler     = "app.lambda_handler"
  runtime     = "python3.12"
  timeout     = 60
  memory_size = 256

  environment {
    variables = {
      TARGET_BUCKET = aws_s3_bucket.target.bucket
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy.s3_access
  ]
}

# Existing source bucket Lambda permission
resource "aws_lambda_permission" "allow_s3" {
  statement_id   = "AllowExecutionFromSourceS3"
  action         = "lambda:InvokeFunction"
  function_name  = aws_lambda_function.copy_function.function_name
  principal      = "s3.amazonaws.com"
  source_arn     = aws_s3_bucket.source.arn
  source_account = data.aws_caller_identity.current.account_id
}

# New Gold bucket Lambda permission
resource "aws_lambda_permission" "allow_gold_s3" {
  statement_id   = "AllowExecutionFromGoldS3"
  action         = "lambda:InvokeFunction"
  function_name  = aws_lambda_function.copy_function.function_name
  principal      = "s3.amazonaws.com"
  source_arn     = data.aws_s3_bucket.gold.arn
  source_account = data.aws_caller_identity.current.account_id
}

# Preserve existing source bucket notification
resource "aws_s3_bucket_notification" "source_notification" {
  bucket = aws_s3_bucket.source.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.copy_function.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = var.source_prefix
    filter_suffix       = var.source_suffix
  }

  depends_on = [aws_lambda_permission.allow_s3]
}

# New Databricks Gold S3 notification
resource "aws_s3_bucket_notification" "gold_notification" {
  bucket = data.aws_s3_bucket.gold.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.copy_function.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "transformed/gold/"
    filter_suffix       = ".csv"
  }

  depends_on = [aws_lambda_permission.allow_gold_s3]
}