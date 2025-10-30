resource "random_password" "root_password" {
  length           = 16
  # Ensure all complexity requirements are met:
  lower            = true
  upper            = true
  number           = true
  special          = true
  # Use the same list of allowed special characters, if desired:
  override_special = "%*()-_=+[]{}?"
  # Prevent issues if the generated string starts or ends with a hyphen
  keepers = {
    # Add a keeper to force a new password if you ever want to reset it
    # without changing the resource definition (e.g., set to timestamp())
    always_new = 0 
  }
}

resource "google_sql_user" "root" {
  name     = "root"
  instance = google_sql_database_instance.default.name
  password = random_string.root_password.result
  project = google_sql_database_instance.default.project
}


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
      private_network                               = var.vpc_id
      allocated_ip_range                            =var.allocated_ip_range
      enable_private_path_for_google_cloud_services = false
    }
#    dynamic "database_flags" {
#      for_each = var.database_flags
#      content {
#        name  = database_flags.value.name
#        value = database_flags.value.value
#      }
#    }
    backup_configuration {
      enabled = true
      binary_log_enabled = var.binary_log_enable
    }
  }
  root_password = random_string.root_password.result
}
 
