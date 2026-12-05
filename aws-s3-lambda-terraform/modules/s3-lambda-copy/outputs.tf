output "source_bucket_name" {
  description = "Source S3 bucket name"
  value       = aws_s3_bucket.source.bucket
}

output "target_bucket_name" {
  description = "Target S3 bucket name"
  value       = aws_s3_bucket.target.bucket
}

output "lambda_function_name" {
  description = "Lambda function name"
  value       = aws_lambda_function.copy_function.function_name
}

output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = aws_lambda_function.copy_function.arn
}
