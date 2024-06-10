
resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = {
    for dataset_id in var.dataset_ids : dataset_id => {
      for member in var.iam_members : "${dataset_id}-${member.role}-${member.member}" => {
        dataset_id = dataset_id
        role       = member.role
        member     = member.member
      }
    }
  }

  project    = var.project
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}
