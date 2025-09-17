resource "google_bigquery_dataset" "this" {
  project    = var.project_id
  dataset_id = var.dataset_id
  location   = var.location
  labels     = var.labels

  # IAM access permissions
  dynamic "access" {
    for_each = var.access_permissions
    content {
      role           = access.value.role
      user_by_email  = [for m in access.value.members : m if startswith(m, "user:")]
      group_by_email = [for m in access.value.members : m if startswith(m, "group:")]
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
      role = "roles/bigquery.dataViewer"
    }
  }

  # Authorized datasets
  dynamic "access" {
    for_each = var.authorized_datasets
    content {
      dataset {
        project_id = access.value.project_id
        dataset_id = access.value.dataset_id
      }
      target_types = access.value.target_types
      role         = access.value.role
    }
  }
}