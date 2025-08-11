locals {
  use_automatic_replication = try(var.replication.automatic, false)
  user_managed_replicas     = try(var.replication.userManaged.replicas, [])
}

resource "google_secret_manager_secret" "this" {
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    # Automatic replication
    automatic {} # This is the correct block for automatic replication

    # User managed replication
    user_managed {
      dynamic "replicas" {
        for_each = local.use_automatic_replication ? [] : local.user_managed_replicas
        content {
          location = replicas.value.location
        }
      }
    }
  }
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each = { for b in var.iam_bindings : "${b.role}" => b }
  secret_id = google_secret_manager_secret.this.id
  role      = each.value.role
  members   = each.value.members
}