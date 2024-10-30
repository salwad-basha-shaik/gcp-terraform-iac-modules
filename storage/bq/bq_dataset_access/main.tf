locals {
  updated_roles = {
    for idx, pd in var.project_dataset_list :
    "${pd.project}-${join("-", pd.dataset_ids)}-${pd.role}-${idx}" => pd.role == "write" ? "roles/bigquery.dataEditor" : "roles/bigquery.dataViewer"
  }
}

resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = { for idx, pd in var.project_dataset_list : "${pd.project}-${join("-", pd.dataset_ids)}-${pd.role}-${idx}" => pd }

  dataset_id = each.value.dataset_ids[0]
  role       = local.updated_roles["${each.key}"]

  member     = each.value.iam_members[0]
  project    = each.value.project_id
}