output "bucket_names" {
  description = "Names of all created GCS buckets"
  value       = { for k, b in google_storage_bucket.bucket : k => b.name }
}

output "bucket_urls" {
  description = "URLs of all created GCS buckets"
  value       = { for k, b in google_storage_bucket.bucket : k => b.url }
}