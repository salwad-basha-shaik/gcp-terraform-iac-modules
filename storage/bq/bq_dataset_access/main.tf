locals {
  updated_roles = {
    for pd in var.project_dataset_list :
    "${pd.project}-${join("-", pd.dataset_ids)}-${pd.role}" => pd.role == "write" ? "roles/bigquery.dataEditor" : "roles/bigquery.dataViewer"
  }
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = { for pd in var.project_dataset_list : "${pd.project}-${join("-", pd.dataset_ids)}-${pd.role}" => pd }

  dataset_id = each.value.dataset_ids
  role       = local.updated_roles["${each.key}"]

  member     = each.value.iam_members
  project    = each.value.project_id
}