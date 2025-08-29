output "dataset_ids" {
  value = [for instance in google_bigquery_dataset_access.access : instance.dataset_id]
}