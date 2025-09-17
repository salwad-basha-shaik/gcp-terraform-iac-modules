locals {
  # Safely flatten access_permissions into individual role-member mappings
  flattened_access_permissions = flatten([
    for entry in var.access_permissions : [
      for member in entry.members : (
        length(split(member, ":")) == 2 ? {
          role         = entry.role
          member_type  = split(member, ":")[0]
          member_value = split(member, ":")[1]
        } : (
          throw("Invalid member format: '${member}'. Expected format 'type:value', e.g., 'user:someone@example.com'")
        )
      )
    ]
  ])
}

resource "google_bigquery_dataset" "dataset" {
  project                     = var.project_id
  dataset_id                  = var.dataset_id
  friendly_name               = var.dataset_name
  description                 = var.description
  location                    = var.location
  delete_contents_on_destroy = var.delete_contents_on_destroy
  default_table_expiration_ms     = var.default_table_expiration_ms
  max_time_travel_hours           = var.max_time_travel_hours
  storage_billing_model           = var.storage_billing_model
  labels                          = var.labels
  resource_tags                   = var.resource_tags
  default_partition_expiration_ms = var.default_partition_expiration_ms

  lifecycle {
    prevent_destroy = true
  }

  # Authorized views
  dynamic "access" {
    for_each = var.authorized_views
    content {
      view {
        project_id = access.value.project_id
        dataset_id = access.value.dataset_id
        table_id   = access.value.table_id
      }
    }
  }

  # Flattened IAM access permissions
  dynamic "access" {
    for_each = local.flattened_access_permissions
    content {
      role = access.value.role

      user_by_email  = access.value.member_type == "user"  ? access.value.member_value : null
      group_by_email = access.value.member_type == "group" ? access.value.member_value : null
      domain         = access.value.member_type == "domain" ? access.value.member_value : null
      special_group  = access.value.member_type == "specialGroup" ? access.value.member_value : null
    }
  }

  # Authorized datasets
  dynamic "access" {
    for_each = var.authorized_datasets
    content {
      dataset {
        dataset {
          project_id = access.value.project_id
          dataset_id = access.value.dataset_id
        }
        target_types = access.value.target_types
      }
    }
  }
}
