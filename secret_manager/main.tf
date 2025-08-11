resource "google_secret_manager_secret" "main" {
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    auto = true
  }
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each = { for b in var.iam_bindings : b.role => b }
  secret_id = google_secret_manager_secret.main.id
  role      = each.value.role
  members   = each.value.members
}