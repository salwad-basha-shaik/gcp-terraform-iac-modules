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
  project                         = var.project_id
  labels                          = var.labels
  resource_tags                   = var.resource_tags
  default_partition_expiration_ms = var.default_partition_expiration_ms
  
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