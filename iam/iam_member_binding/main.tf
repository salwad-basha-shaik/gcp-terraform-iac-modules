resource "google_organization_iam_member" "org_iam_member" {
  # Removed count as you're using for_each
  org_id  = var.org_id
  for_each = var.org_id != "" ? {
    for m in var.iam_members : "${m.role} ${m.member}" => m
  } : {}
  role    = each.value.role
  member  = each.value.member
}

resource "google_project_iam_member" "project_iam_member" {
  # Removed count as you're using for_each
  project = var.project_id
  for_each = var.project_id != "" ? {  # Added newline after the condition
    for m in var.iam_members : "${m.role} ${m.member}" => m
  } : {}
  role    = each.value.role
  member  = each.value.member
}
