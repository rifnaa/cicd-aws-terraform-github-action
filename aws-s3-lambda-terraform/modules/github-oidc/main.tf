#data "aws_iam_openid_connect_provider" "github" {
#  arn = "arn:aws:iam::920372998805:oidc-provider/token.actions.githubusercontent.com"
#}

resource "aws_iam_role" "github_actions_role" {
  name = "${var.project_name}-github-actions-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = "arn:aws:iam::920372998805:oidc-provider/token.actions.githubusercontent.com"
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
        }

        StringLike = {
          "token.actions.githubusercontent.com:sub" = "repo:${var.github_owner}@*/${var.github_repository}@*:ref:refs/heads/${var.github_branch}"
        }
      }
    }]
  })
}

# DEMONSTRATION ONLY: broad permissions simplify initial deployment.
# Replace with a reviewed least-privilege policy before production.
resource "aws_iam_role_policy_attachment" "github_admin" {
  role       = aws_iam_role.github_actions_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
