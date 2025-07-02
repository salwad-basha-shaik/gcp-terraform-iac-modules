locals {
  // HA method using REGIONAL availability_type requires point in time recovery to be enabled
  // Determine point_in_time_recovery_enabled for PostgreSQL and SQL Server
  point_in_time_recovery_enabled_pg_sql = var.availability_type == "REGIONAL" ? lookup(var.backup_configuration, "point_in_time_recovery_enabled", true) : lookup(var.backup_configuration, "point_in_time_recovery_enabled", false)

  // Determine binary_log_enabled for MySQL
  binary_log_enabled_mysql              = var.availability_type == "REGIONAL" ? lookup(var.backup_configuration, "binary_log_enabled", true) : lookup(var.backup_configuration, "binary_log_enabled", false)

  backups_enabled = var.availability_type == "REGIONAL" ? lookup(var.backup_configuration, "enabled", true) : lookup(var.backup_configuration, "enabled", false)
  retained_backups = lookup(var.backup_configuration, "retained_backups", null)
  retention_unit = lookup(var.backup_configuration, "retention_unit", null)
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


resource "google_sql_database_instance" "default" {
  name                = var.db_name
  project             = var.project_id
  region              = var.region
  database_version    = var.database_version
  deletion_protection = var.deletion_protection
  

  settings {
    tier = var.db_machine_type
    edition             = var.edition
    availability_type = var.availability_type
    deletion_protection_enabled  = var.deletion_protection_enabled
    user_labels = var.labels
    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = var.vpc_id
      allocated_ip_range                            =var.allocated_ip_range
      enable_private_path_for_google_cloud_services = false
    }

    dynamic "backup_configuration" {
      for_each = [var.backup_configuration]
      content {
        enabled      = true
        start_time   = lookup(backup_configuration.value, "start_time", null)
        location     = lookup(backup_configuration.value, "location", null)

        // Conditionally set point_in_time_recovery_enabled or binary_log_enabled
        // PostgreSQL and SQL Server
        point_in_time_recovery_enabled = (substr(var.database_version, 0, 8) == "POSTGRES" || substr(var.database_version, 0, 8) == "SQLSERVE") ? local.point_in_time_recovery_enabled_pg_sql : null
        // MySQL
        binary_log_enabled             = (substr(var.database_version, 0, 5) == "MYSQL") ? local.binary_log_enabled_mysql : null

        transaction_log_retention_days = lookup(backup_configuration.value, "transaction_log_retention_days", null)

        dynamic "backup_retention_settings" {
          for_each = local.retained_backups != null || local.retention_unit != null ? [var.backup_configuration] : []
          content {
            retained_backups = local.retained_backups
            retention_unit   = local.retention_unit
          }
        }
      }
    }

    dynamic "deny_maintenance_period" {
      for_each =  var.deny_maintenance_period
      content {
        end_date   = lookup(deny_maintenance_period.value, "end_date", null)
        start_date = lookup(deny_maintenance_period.value, "start_date", null)
        time       = lookup(deny_maintenance_period.value, "time", null)
      }
    }

    dynamic "maintenance_window" {
      for_each = ["maintenance_window"]
      content {
        day          = var.maintenance_window_day
        hour         = var.maintenance_window_hour
        update_track = var.maintenance_window_update_track
      }
    }

    #backup_configuration {
    #  enabled = true
    #  binary_log_enabled = var.binary_log_enable
   # }
  }
  root_password = random_string.root_password.result
}

