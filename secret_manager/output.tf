output "secret_name" {
  value = google_secret_manager_secret.main.name
}
output "secret_id" {
  value = google_secret_manager_secret.main.secret_id
}
output "secret_project" {
  value = google_secret_manager_secret.main.project
}