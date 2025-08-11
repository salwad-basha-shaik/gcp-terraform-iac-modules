output "secret_name" {
  value = google_secret_manager_secret.this.name
}

output "secret_id" {
  value = google_secret_manager_secret.this.secret_id
}

output "secret_project" {
  value = google_secret_manager_secret.this.project
}