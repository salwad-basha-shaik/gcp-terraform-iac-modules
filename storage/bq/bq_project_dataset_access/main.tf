resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = { for pd in var.project_dataset_list : "${pd.project}-${pd.dataset_ids}-${pd.role}" => pd }

  dataset_id = each.value.dataset_ids
  role       = each.value.role

  member = each.value.iam_members
}