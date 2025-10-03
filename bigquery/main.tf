resource "google_bigquery_dataset" "dataset" {
  project    = var.project_id
  dataset_id = var.dataset_id
  friendly_name                   = var.dataset_name
  description                     = var.description
  location                        = var.location
  delete_contents_on_destroy      = var.delete_contents_on_destroy
  default_table_expiration_ms     = var.default_table_expiration_ms
  max_time_travel_hours           = var.max_time_travel_hours
  storage_billing_model           = var.storage_billing_model
  labels                          = var.labels
  resource_tags                   = var.resource_tags
  default_partition_expiration_ms = var.default_partition_expiration_ms
  lifecycle {
    prevent_destroy = true
  }

  # IAM access permissions
  dynamic "access" {
    for_each = flatten([
      for perm in var.access_permissions : [
        for member in perm.members : {
          role   = perm.role
          member = member
        }
      ]
    ])
    content {
      role = access.value.role
      user_by_email  = startswith(access.value.member, "user:")  ? replace(access.value.member, "user:", "")  : null
      group_by_email = startswith(access.value.member, "group:") ? replace(access.value.member, "group:", "") : null
      iam_member     = startswith(access.value.member, "serviceAccount:") ? access.value.member : null
    }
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