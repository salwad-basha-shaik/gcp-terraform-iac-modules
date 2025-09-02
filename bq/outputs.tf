output "dataset_self_link" {
  value       = google_bigquery_dataset.this.self_link
  description = "The self-link of the managed BigQuery dataset."
}