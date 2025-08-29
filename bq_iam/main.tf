resource "google_bigquery_dataset_access" "access" {
  for_each = var.access

  project    = var.project
  dataset_id = var.dataset_id

  role          = each.value.role
  domain        = lookup(each.value, "domain", null)
  group_by_email = lookup(each.value, "group_by_email", null)
  user_by_email  = lookup(each.value, "user_by_email", null)
  special_group  = lookup(each.value, "special_group", null)
}