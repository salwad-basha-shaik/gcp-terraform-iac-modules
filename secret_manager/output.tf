output "secret_name" {
  value = local.use_automatic_replication ? google_secret_manager_secret.automatic[0].name : google_secret_manager_secret.user_managed[0].name
}

output "secret_id" {
  value = local.use_automatic_replication ? google_secret_manager_secret.automatic[0].secret_id : google_secret_manager_secret.user_managed[0].secret_id
}

output "secret_project" {
  value = local.use_automatic_replication ? google_secret_manager_secret.automatic[0].project : google_secret_manager_secret.user_managed[0].project
}