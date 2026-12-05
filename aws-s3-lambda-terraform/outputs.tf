output "source_bucket_name" {
  description = "Source S3 bucket"
  value       = module.s3_lambda_copy.source_bucket_name
}

output "target_bucket_name" {
  description = "Target S3 bucket"
  value       = module.s3_lambda_copy.target_bucket_name
}

output "lambda_function_name" {
  description = "Lambda function"
  value       = module.s3_lambda_copy.lambda_function_name
}

output "github_actions_role_arn" {
  description = "Set this as the GitHub Actions repository variable AWS_ROLE_ARN"
  value       = module.github_oidc.github_actions_role_arn
}

output "github_oidc_provider_arn" {
  description = "GitHub OIDC provider ARN"
  value       = module.github_oidc.github_oidc_provider_arn
}
