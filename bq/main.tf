resource "google_bigquery_dataset" "dataset" {
  project    = var.project_id
  dataset_id = var.dataset_id
  location   = var.location
 
  # Manage both IAM roles and authorized views in the access block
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
 
  dynamic "access" {
    for_each = var.access_roles
    content {
      role           = access.value.role
      user_by_email  = access.value.user_by_email
      group_by_email = access.value.group_by_email
      domain         = access.value.domain
      special_group  = access.value.special_group
    }
  }

  dynamic "access" {
    for_each = var.authorized_datasets
    content {
      dataset {
        project_id = access.value.project_id
        dataset_id = access.value.dataset_id
      }
      target_types = ["VIEWS"]
    }
  }
}

