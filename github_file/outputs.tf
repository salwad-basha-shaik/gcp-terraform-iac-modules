output "file_url" {
  description = "The URL of the updated file in the GitHub repository"
  value       = github_repository_file.example.html_url
}