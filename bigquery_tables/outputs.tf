output "table_names" {
  value = [for t in google_bigquery_table.table : t.table_id]
}
