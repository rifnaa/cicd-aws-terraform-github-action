module "github_oidc" {
  source = "./modules/github-oidc"

  project_name      = var.project_name
  github_owner      = var.github_owner
  github_repository = var.github_repository
  github_branch     = var.github_branch
}

module "s3_lambda_copy" {
  source = "./modules/s3-lambda-copy"

  project_name       = var.project_name
  source_bucket_name = var.source_bucket_name
  target_bucket_name = var.target_bucket_name
  source_prefix      = var.source_prefix
  source_suffix      = var.source_suffix

  gold_bucket_name = var.gold_bucket_name
}