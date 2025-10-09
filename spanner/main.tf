resource "google_spanner_instance" "main" {
  project          = var.project_id
  config           = var.config
  display_name     = var.display_name
  name             = var.instance_name
  num_nodes        = var.num_nodes
  processing_units = var.processing_units
  edition          = var.edition
  labels           = var.labels
  force_destroy    = var.force_destroy

  dynamic "autoscaling_config" {
    for_each = var.autoscaling_config != null ? [var.autoscaling_config] : []
    content {
      autoscaling_limits {
        max_nodes         = autoscaling_config.value.max_nodes
        max_processing_units = autoscaling_config.value.max_processing_units
        min_nodes         = autoscaling_config.value.min_nodes
        min_processing_units = autoscaling_config.value.min_processing_units
      }
      autoscaling_targets {
        high_priority_cpu_utilization_percent = autoscaling_config.value.high_priority_cpu_utilization_percent
        storage_utilization_percent           = autoscaling_config.value.storage_utilization_percent
      }
    }
  }

  timeouts {
    create = var.timeout_create
    update = var.timeout_update
    delete = var.timeout_delete
  }
}

resource "google_spanner_database" "databases" {
  for_each = { for db in var.databases : db.name => db }

  instance                  = google_spanner_instance.main.name
  name                      = each.value.name
  project                   = var.project_id
  version_retention_period  = each.value.version_retention_period
  deletion_protection       = each.value.deletion_protection
  enable_drop_protection    = each.value.enable_drop_protection
  database_dialect          = each.value.database_dialect

  # DDL for database roles
  ddl = compact(concat(
    # Create roles only
    [for role in coalesce(each.value.roles, []) : "CREATE ROLE ${role.name}"],
    # Grant permissions to roles (only if grants are provided)
    flatten([
      for role in coalesce(each.value.roles, []) : coalesce(role.grants, [])
    ])
    # Note: role_grants (GRANT ROLE to IAM principals) cannot be done via DDL
    # Use IAM bindings instead for external principals
  ))

  dynamic "encryption_config" {
    for_each = each.value.encryption_config != null ? [each.value.encryption_config] : []
    content {
      kms_key_name = encryption_config.value.kms_key_name
    }
  }

  timeouts {
    create = var.timeout_create
    update = var.timeout_update
    delete = var.timeout_delete
  }
}

# Spanner Database IAM bindings
resource "google_spanner_database_iam_binding" "database_bindings" {
  for_each = {
    for binding in local.database_iam_bindings : "${binding.database}_${binding.role}" => binding
  }

  instance = google_spanner_instance.main.name
  database = each.value.database
  role     = each.value.role
  members  = each.value.members
  project  = var.project_id

  # Ensure database is created before applying IAM bindings
  depends_on = [google_spanner_database.databases]

  dynamic "condition" {
    for_each = each.value.condition != null ? [each.value.condition] : []
    content {
      title       = condition.value.title
      description = condition.value.description
      expression  = condition.value.expression
    }
  }
}

# Spanner Instance IAM bindings
resource "google_spanner_instance_iam_binding" "instance_bindings" {
  for_each = {
    for binding in var.instance_iam_bindings : binding.role => binding
  }

  instance = google_spanner_instance.main.name
  role     = each.value.role
  members  = each.value.members
  project  = var.project_id

  # Ensure instance is created before applying IAM bindings
  depends_on = [google_spanner_instance.main]

  dynamic "condition" {
    for_each = each.value.condition != null ? [each.value.condition] : []
    content {
      title       = condition.value.title
      description = condition.value.description
      expression  = condition.value.expression
    }
  }
}

locals {
  database_iam_bindings = flatten([
    for db in var.databases : [
      for binding in coalesce(db.iam_bindings, []) : {
        database  = db.name
        role      = binding.role
        members   = binding.members
        condition = binding.condition
      }
    ]
  ])
}