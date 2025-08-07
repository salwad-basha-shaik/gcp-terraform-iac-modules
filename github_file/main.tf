provider "github" {
  token = var.github_token
}

resource "github_repository_file" "file" {
  repository = var.repo_name
  file       = var.file_path
  content    = var.file_content
  commit_message = var.commit_message

  # Optional: Specify the branch if needed
  branch     = var.branch
}