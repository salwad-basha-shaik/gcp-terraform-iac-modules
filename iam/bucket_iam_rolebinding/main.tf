resource "google_storage_bucket_iam_member" "members" {
  for_each = {
    for m in var.iam_members : "${m.role} ${m.member}" => m
  }
  bucket = var.bucket_name
  role   = each.value.role
  member = each.value.member
}