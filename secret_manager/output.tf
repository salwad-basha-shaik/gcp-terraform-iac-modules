output "secret_name" {
  value = google_secret_manager_secret.automatic.name
}
output "secret_id" {
  value = google_secret_manager_secret.automatic.secret_id
}
output "secret_project" {
  value = google_secret_manager_secret.automatic.project
}