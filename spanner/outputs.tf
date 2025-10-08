output "instance_id" {
  description = "The ID of the Spanner instance"
  value       = google_spanner_instance.main.id
}

output "instance_name" {
  description = "The name of the Spanner instance"
  value       = google_spanner_instance.main.name
}

output "instance_state" {
  description = "The current state of the Spanner instance"
  value       = google_spanner_instance.main.state
}

output "instance_config" {
  description = "The config of the Spanner instance"
  value       = google_spanner_instance.main.config
}

output "database_ids" {
  description = "The IDs of the created Spanner databases"
  value       = [for db in google_spanner_database.databases : db.id]
}

output "database_names" {
  description = "The names of the created Spanner databases"
  value       = [for db in google_spanner_database.databases : db.name]
}

output "database_states" {
  description = "The states of the created Spanner databases"
  value       = { for name, db in google_spanner_database.databases : name => db.state }
}

output "instance_effective_labels" {
  description = "All labels (key/value pairs) present on the instance"
  value       = google_spanner_instance.main.effective_labels
}

output "instance_terraform_labels" {
  description = "The combination of labels configured directly on the resource and default labels"
  value       = google_spanner_instance.main.terraform_labels
}

output "database_effective_labels" {
  description = "All labels (key/value pairs) present on each database"
  value       = { for name, db in google_spanner_database.databases : name => db.effective_labels }
}

output "database_terraform_labels" {
  description = "The combination of labels configured directly on each database and default labels"
  value       = { for name, db in google_spanner_database.databases : name => db.terraform_labels }
}