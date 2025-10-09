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
########################################
# Database IAM via authoritative policy #
########################################

# Build per-database IAM policies from inputs (only for DBs that define bindings)
data "google_iam_policy" "database" {
  for_each = local.database_bindings_by_db

  dynamic "binding" {
    for_each = each.value
    content {
      role    = binding.value.role
      members = binding.value.members

      dynamic "condition" {
        for_each = binding.value.condition != null ? [binding.value.condition] : []
        content {
          title       = condition.value.title
          description = try(condition.value.description, null)
          expression  = condition.value.expression
        }
      }
    }
  }
}

resource "google_spanner_database_iam_policy" "database_policy" {
  for_each = local.database_bindings_by_db

  project  = var.project_id
  instance = google_spanner_instance.main.name
  database = each.key

  policy_data = data.google_iam_policy.database[each.key].policy_data

  # Ensure database is created before applying IAM policy
  depends_on = [google_spanner_database.databases]
}

# Spanner Instance IAM bindings
######################################
# Instance IAM via authoritative policy
######################################

# Build instance-level IAM policy only when there are bindings
locals {
  instance_has_bindings   = length(var.instance_iam_bindings) > 0
}

data "google_iam_policy" "instance" {
  count = local.instance_has_bindings ? 1 : 0

  dynamic "binding" {
    for_each = var.instance_iam_bindings
    content {
      role    = binding.value.role
      members = binding.value.members

      dynamic "condition" {
        for_each = binding.value.condition != null ? [binding.value.condition] : []
        content {
          title       = condition.value.title
          description = try(condition.value.description, null)
          expression  = condition.value.expression
        }
      }
    }
  }
}

resource "google_spanner_instance_iam_policy" "instance_policy" {
  count = local.instance_has_bindings ? 1 : 0

  project  = var.project_id
  instance = google_spanner_instance.main.name

  policy_data = data.google_iam_policy.instance[0].policy_data

  # Ensure instance is created before applying IAM policy
  depends_on = [google_spanner_instance.main]
}

locals {
  # Map of database_name => list of IAM bindings used to build per-database policies
  database_bindings_by_db = {
    for db in var.databases : db.name => coalesce(db.iam_bindings, [])
    if length(coalesce(db.iam_bindings, [])) > 0
  }
}