locals {
  iam_to_primitive = {
    "roles/bigquery.dataOwner" : "OWNER"
    "roles/bigquery.dataEditor" : "WRITER"
    "roles/bigquery.dataViewer" : "READER"
  }
}

resource "google_bigquery_dataset_access" "domain1" {
  # provider   = google-beta
  project    = var.project
  dataset_id = var.dataset_id
  dynamic "access" {
    for_each = var.access
    content {
      role = lookup(local.iam_to_primitive, access.value.role, access.value.role)
      domain         = lookup(access.value, "domain", "")
      group_by_email = lookup(access.value, "group_by_email", "")
      user_by_email  = lookup(access.value, "user_by_email", "")
      special_group  = lookup(access.value, "special_group", "")
    }
  }
}