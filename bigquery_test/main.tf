resource "google_bigquery_dataset" "this" {
  project      = var.project_id
  dataset_id   = var.dataset_id
  location     = var.location
  labels       = var.labels

  access {
    for_each = { for idx, perm in var.access_permissions : idx => perm }
    role     = each.value.role
    user_by_email  = [for m in each.value.members : m if startswith(m, "user:")]
    group_by_email = [for m in each.value.members : m if startswith(m, "group:")]
  }

  authorized_view {
    for av in var.authorized_views : 
    {
      project_id = av.project_id
      dataset_id = av.dataset_id
      table_id   = av.table_id
    }
  }

  authorized_dataset {
    for ad in var.authorized_datasets : 
    {
      project_id = ad.project_id
      dataset_id = ad.dataset_id
    }
  }
}