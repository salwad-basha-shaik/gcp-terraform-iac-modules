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
    dynamic "automatic" {
      for_each = local.use_automatic_replication ? [1] : []
      content {}
    }

    # User-managed replication
    dynamic "user_managed" {
      for_each = local.use_automatic_replication ? [] : [1]
      content {
        dynamic "replicas" {
          for_each = local.user_managed_replicas
          content {
            location = replicas.value.location
          }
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