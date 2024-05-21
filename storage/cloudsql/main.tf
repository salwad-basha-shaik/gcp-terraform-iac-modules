resource "google_sql_database_instance" "default" {
  provider = google-beta
  name                = var.db_name
  project             = var.project_id
  region              = var.region
  database_version    = var.database_version
  deletion_protection = var.deletion_protection
  

  settings {

    availability_type = var.availability_type
    user_labels = var.labels
    backup_configuration {
      backup_retention_settings {
        retained_backups = 8
        retention_unit   = "COUNT"
      }
    enabled                        = true
    location                       = "us"
    start_time                     = "05:00"
    transaction_log_retention_days = 7
    }
    collation             = "SQL_Latin1_General_CP1_CI_AS"
    disk_autoresize       = true
    disk_autoresize_limit = 0
    disk_size             = 100
    disk_type             = "PD_SSD"
    ip_configuration {
      ipv4_enabled    = false
      private_network = var.vpc_id
    }

    pricing_plan = "PER_USE"

    backup_configuration {
      enabled = true
      binary_log_enabled = true
    }
    tier = var.db_machine_type
  }
}

resource "random_string" "root_password" {
  length           = 16
  override_special = "%*()-_=+[]{}?"
}

resource "google_sql_user" "root" {
  name     = "root"
  instance = google_sql_database_instance.default.name
  password = random_string.root_password.result
}
