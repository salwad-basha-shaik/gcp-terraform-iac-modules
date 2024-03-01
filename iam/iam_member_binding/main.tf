resource "google_project_iam_member" "project_iam_member" {
  # for_each = toset(var.project_roles)
  project  = var.project_id
  for_each = {
    for m in var.iam_members : "${m.role} ${m.member}" => m
  }
  role   = each.value.role
  member = each.value.member
}