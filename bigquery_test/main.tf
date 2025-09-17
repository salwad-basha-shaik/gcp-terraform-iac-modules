resource "google_bigquery_dataset" "this" {
  project    = var.project_id
  dataset_id = var.dataset_id
  location   = var.location
  labels     = var.labels

  dynamic "access" {
    for_each = var.access_permissions
    content {
      role           = access.value.role
      user_by_email  = [for m in access.value.members : m if startswith(m, "user:")]
      group_by_email = [for m in access.value.members : m if startswith(m, "group:")]
    }
  }

  dynamic "access" {
    for_each = var.authorized_datasets
    content {
      role = access.value.role
      dataset {
        project_id = access.value.project_id
        dataset_id = access.value.dataset_id
      }
      target_types = access.value.target_types
    }
  }

  dynamic "authorized_view" {
    for_each = var.authorized_views
    content {
      project_id = authorized_view.value.project_id
      dataset_id = authorized_view.value.dataset_id
      table_id   = authorized_view.value.table_id
    }
  }
}