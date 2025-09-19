output "bucket" {
  description = "The created storage bucket"
  value       = google_storage_bucket.bucket
}

output "name" {
  description = "Bucket name."
  value       = google_storage_bucket.bucket.name
}

output "url" {
  description = "Bucket URL."
  value       = google_storage_bucket.bucket.url
}

output "sanitized_lifecycle_rules" {
  description = "Lifecycle rules after filtering null/empty values."
  value       = local.sanitized_lifecycle_rules
}