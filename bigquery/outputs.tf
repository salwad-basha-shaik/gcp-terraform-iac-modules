output "dataset_id" {
  value = google_bigquery_dataset.dataset.dataset_id
}

output "dataset_name" {
  value = google_bigquery_dataset.dataset.dataset_id
}

output "table_names" {
  value = [for t in google_bigquery_table.table : t.table_id]
}