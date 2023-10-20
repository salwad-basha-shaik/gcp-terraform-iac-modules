resource "google_sql_database_instance" "default" {
  name                = var.db_name
  project             = var.project_id
  region              = var.region
  database_version    = var.database_version
  deletion_protection = var.deletion_protection
  

  settings {
    tier = var.db_machine_type
    availability_type = var.availability_type
    user_labels = var.user_labels
    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = "projects/${var.project_id}/global/networks/${var.vpc_name}"
      enable_private_path_for_google_cloud_services = true
      require_ssl                                   = true
    }
    backup_configuration {
      enabled = true
    }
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