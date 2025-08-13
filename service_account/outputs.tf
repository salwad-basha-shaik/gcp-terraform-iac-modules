output "email" {
  description = "The email of the created service account"
  value       = google_service_account.default.email
}

output "unique_id" {
  description = "Unique numerical ID of the service account"
  value       = google_service_account.default.unique_id
}

output "member" {
  description = "The service account IAM member string (serviceAccount:<email>)"
  value       = "serviceAccount:${google_service_account.default.email}"
}
