# main.tf


resource "google_service_account" "sa" {
  account_id   = var.account_id
  display_name = var.display_name
}

resource "google_service_account_iam_binding" "sa_iam_binding" {
  service_account_id = google_service_account.sa.name
  count              = length(var.roles)

  role    = var.roles[count.index]
  members = var.members
}
