module "common" {
  source      = "../common/"
  platform    = var.platform
  environment = var.environment
  labels      = var.labels
}

resource "google_bigquery_dataset" "dataset" {
  dataset_id                      = var.dataset_id
  friendly_name                   = var.dataset_name
  description                     = var.description
  location                        = var.location
  delete_contents_on_destroy      = var.delete_contents_on_destroy
  default_table_expiration_ms     = var.default_table_expiration_ms
  max_time_travel_hours           = var.max_time_travel_hours
  storage_billing_model           = var.storage_billing_model
  project                         = module.common.project_id
  default_partition_expiration_ms = var.default_partition_expiration_ms

  labels = module.common.labels

  dynamic "default_encryption_configuration" {
    for_each = var.encryption_key == null ? [] : [var.encryption_key]
    content {
      kms_key_name = var.encryption_key
    }
  }
}

resource "google_dataset_iam_policy" "iam_policy" {
  for_each = {
    for binding in var.iam_policy : "${binding.dataset_id}|${binding.role}" => binding
  }

  dataset_id = google_bigquery_dataset.dataset.dataset_id
  role       = each.value.role
  members    = each.value.members
}

resource "google_bigquery_dataset_iam_binding" "iam_bindings" {
  for_each = {
    for binding in var.iam_bindings : "${binding.dataset_id}|${binding.role}" => binding
  }

  dataset_id = google_bigquery_dataset.dataset.dataset_id
  role       = each.value.role
  members    = each.value.members
}
