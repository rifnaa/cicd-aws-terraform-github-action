output "github_actions_role_arn" {
  description = "Set this as the GitHub Actions repository variable AWS_ROLE_ARN"
  value       = aws_iam_role.github_actions_role.arn
}

output "github_oidc_provider_arn" {
  description = "GitHub OIDC identity provider ARN"
  value       = data.aws_iam_openid_connect_provider.github.arn
}
