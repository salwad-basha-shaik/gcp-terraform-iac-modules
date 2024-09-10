resource "google_folder_iam_member" "folder_iam_additive" {
  for_each = {
    for m in var.iam_members : "${m.role} ${m.member}" => m
  }
  folder = var.folders
  role   = each.value.role
  member = each.value.member
}