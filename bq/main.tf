locals {
  iam_to_primitive = {
    "roles/bigquery.dataOwner"  = "OWNER"
    "roles/bigquery.dataEditor" = "WRITER"
    "roles/bigquery.dataViewer" = "READER"
  }
}

resource "google_bigquery_dataset" "dataset" {
  dataset_id                   = var.dataset_id
  friendly_name                = var.dataset_name
  description                  = var.description
  location                     = var.location
  delete_contents_on_destroy   = var.delete_contents_on_destroy
  default_table_expiration_ms  = var.default_table_expiration_ms
  max_time_travel_hours        = var.max_time_travel_hours
  project                      = var.project_id
  labels                       = var.labels

  dynamic "default_encryption_configuration" {
    for_each = var.encryption_key == null ? [] : [var.encryption_key]
    content {
      kms_key_name = var.encryption_key
    }
  }

  dynamic "access" {
    for_each = var.access
    content {
      role           = lookup(local.iam_to_primitive, access.value.role, access.value.role)
      domain         = try(access.value.domain, null)
      group_by_email = try(access.value.group_by_email, null)
      user_by_email  = try(access.value.user_by_email, null)
      special_group  = try(access.value.special_group, null)

      dynamic "view" {
        for_each = access.value.view != null ? [access.value.view] : []
        content {
          project_id = try(view.value.project_id, null)
          dataset_id = try(view.value.dataset_id, null)
          table_id   = try(view.value.table_id, null)
        }
      }

      dynamic "dataset" {
        for_each = access.value.dataset != null ? [access.value.dataset] : []
        content {
          dataset {
            project_id = try(dataset.value.dataset.project_id, null)
            dataset_id = try(dataset.value.dataset.dataset_id, null)
          }
          target_types = try(dataset.value.target_types, [])
        }
      }
    }
  }
}
