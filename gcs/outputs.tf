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

output "debug_lifecycle_rules" {
  value = var.lifecycle_rules
}

output "debug_lifecycle_rules" {
  value = local.sanitized_lifecycle_rules
}