resource "google_project_iam_member" "dataset_permissions" {
  for_each = { for pd in var.project_dataset_list : "${pd.project}-${pd.dataset_ids}-${pd.role}" => pd }

  project = each.value.project_id
  role    = each.value.role

  dynamic "member" {
    for_each = each.value.iam_members
    content {
      member = member.value
    }
  }

  dynamic "dataset_id" {
    for_each = each.value.dataset_ids
    content {
      dataset_id = dataset_id.value
    }
  }
}