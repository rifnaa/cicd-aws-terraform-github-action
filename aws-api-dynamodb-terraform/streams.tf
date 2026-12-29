data "archive_file" "dynamodb_stream_to_s3_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/dynamodb_stream_to_s3.py"
  output_path = "${path.module}/lambda/dynamodb_stream_to_s3.zip"
}

resource "aws_iam_role" "dynamodb_stream_lambda_role" {
  name = "dynamodb-stream-to-s3-role"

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

resource "aws_iam_role_policy" "dynamodb_stream_policy" {
  name = "dynamodb-stream-to-s3-policy"
  role = aws_iam_role.dynamodb_stream_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:DescribeStream",
          "dynamodb:GetRecords",
          "dynamodb:GetShardIterator",
          "dynamodb:ListStreams"
        ]
        Resource = aws_dynamodb_table.items.stream_arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject"
        ]
        Resource = "arn:aws:s3:::rifnaa-s3-target-buck/dynamodb-raw/items/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "dynamodb_stream_logs" {
  role       = aws_iam_role.dynamodb_stream_lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "dynamodb_stream_to_s3" {
  function_name = "dynamodb-stream-to-s3"

  filename         = data.archive_file.dynamodb_stream_to_s3_zip.output_path
  source_code_hash = data.archive_file.dynamodb_stream_to_s3_zip.output_base64sha256

  role    = aws_iam_role.dynamodb_stream_lambda_role.arn
  runtime = "python3.13"
  handler = "dynamodb_stream_to_s3.lambda_handler"

  timeout     = 30
  memory_size = 128

  environment {
    variables = {
      TARGET_BUCKET = "rifnaa-s3-target-buck"
    }
  }

  depends_on = [
    aws_iam_role_policy.dynamodb_stream_policy,
    aws_iam_role_policy_attachment.dynamodb_stream_logs
  ]
}

resource "aws_lambda_event_source_mapping" "dynamodb_stream_trigger" {
  event_source_arn = aws_dynamodb_table.items.stream_arn
  function_name    = aws_lambda_function.dynamodb_stream_to_s3.arn

  starting_position = "LATEST"
  batch_size        = 10

  function_response_types = [
    "ReportBatchItemFailures"
  ]
}