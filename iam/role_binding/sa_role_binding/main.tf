resource "google_service_account_iam_binding" "iam_binding" {
  service_account_id = var.service_account_id

  for_each = toset(var.roles)

  role    = each.key
  members = var.members
}
