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
      user_by_email  = try(access.value.user_by_email, null)
      group_by_email = try(access.value.group_by_email, null)
      domain         = try(access.value.domain, null)
      special_group  = try(access.value.special_group, null)
    }
  }

  # This block is for authorized datasets.
  # The dataset and target_types arguments must be nested within the 'access' block.
  dynamic "access" {
    for_each = var.authorized_datasets
    content {
      # The `dataset` and `target_types` blocks are correctly nested here.
      dataset {
        project_id = access.value.project_id
        dataset_id = access.value.dataset_id
      }
      target_types = ["VIEWS"]
    }
  }
}