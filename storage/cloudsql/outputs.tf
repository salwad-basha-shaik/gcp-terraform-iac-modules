output "database_instance_connectionname" {
  value = google_sql_database_instance.default.connection_name
}

output "database_instance_selflink" {
  value = google_sql_database_instance.default.self_link
}

output "database_instance_sa" {
  value = google_sql_database_instance.default.service_account_email_address
}

output "database_instance_privateip" {
  value = google_sql_database_instance.default.private_ip_address
}

output "database_instance_password" {
  value = random_string.root_password.result
  sensitive = true
}
