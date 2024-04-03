resource "google_organization_iam_member" "org_iam_member" {
  org_id  = var.org_id
  for_each = {
    for m in var.iam_members : "${m.role} ${m.member}" => m
  }
  role   = each.value.role
  member = each.value.member
}