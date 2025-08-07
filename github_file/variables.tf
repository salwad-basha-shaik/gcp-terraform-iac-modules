variable "github_token" {
  description = "GitHub Personal Access Token"
  type        = string
}

variable "repo_name" {
  description = "The name of the GitHub repository"
  type        = string
}

variable "file_path" {
  description = "The path of the file in the GitHub repository"
  type        = string
}

variable "file_content" {
  description = "The content to write to the file"
  type        = string
}

variable "commit_message" {
  description = "The commit message for the file update"
  type        = string
  default     = "Update file content"
}

variable "branch" {
  description = "The branch to update the file in"
  type        = string
  default     = "main"
}