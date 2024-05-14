resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each   = {
    for m in var.iam_members : "${m.role} ${m.member}" => m
  }
  project    = var.project
  dataset_id = var.dataset_id
  role       = each.value.role
  member     = each.value.member
}
