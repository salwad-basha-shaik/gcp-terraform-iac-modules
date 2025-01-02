resource "google_sql_database_instance" "default" {
  name                = var.db_name
  project             = var.project_id
  region              = var.region
  database_version    = var.database_version
  deletion_protection = var.deletion_protection
  

  settings {
    tier = var.db_machine_type
    availability_type = var.availability_type
    user_labels = var.labels
    ip_configuration {
      ipv4_enabled                                  = false
      # private_network                               = "projects/${var.project_id}/global/networks/${var.vpc_name}"
      private_network                               = "projects/nonprod-shared-l2/global/networks/${var.vpc_name}"
      enable_private_path_for_google_cloud_services = true
      require_ssl                                   = true
    }
    backup_configuration {
      enabled = true
    }
  }
}
