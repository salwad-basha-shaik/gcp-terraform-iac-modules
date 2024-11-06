#output "dataset_id" {
 # description = "The Bigquery Dataset which need access"
 # value       = google_bigquery_dataset_access.access.dataset_id
#}

output "dataset_ids" {
  value = [for instance in google_bigquery_dataset_access.access : instance.dataset_id]
}
