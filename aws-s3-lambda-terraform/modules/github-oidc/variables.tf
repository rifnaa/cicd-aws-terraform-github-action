variable "project_name" {
  description = "Project name used to name the deployment role"
  type        = string
}

variable "github_owner" {
  description = "GitHub username or organization"
  type        = string
  default     = "rifnaa"
}

variable "github_repository" {
  description = "GitHub repository name"
  type        = string
  default     = "cicd-aws-terraform-github-action"
}

variable "github_branch" {
  description = "Branch allowed to assume the deployment role"
  type        = string
  default     = "main"
}
