resource "google_compute_global_address" "private_ip_address" {
  provider = google-beta

  name          = "${var.db_name}-private-ip-address"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = var.vpc_name
}

resource "google_service_networking_connection" "private_vpc_connection" {
  provider = google-beta

  network                 = var.vpc_name
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address.name]
}

resource "google_sql_database_instance" "default" {
  provider = google-beta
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
    }
    backup_configuration {
      enabled = true
      binary_log_enabled = true
    }
  }
  depends_on = [google_service_networking_connection.private_vpc_connection]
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