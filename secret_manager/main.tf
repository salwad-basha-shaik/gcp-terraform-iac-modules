locals {
  use_automatic_replication = try(var.replication.automatic, false)
  user_managed_replicas     = try(var.replication.userManaged.replicas, [])
}

resource "google_secret_manager_secret" "automatic" {
  count     = local.use_automatic_replication ? 1 : 0
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    automatic = true
  }
}

resource "google_secret_manager_secret" "user_managed" {
  count     = local.use_automatic_replication ? 0 : 1
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    user_managed {
      dynamic "replicas" {
        for_each = local.user_managed_replicas
        content {
          location = replicas.value.location
        }
      }
    }
  }
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each = { for b in var.iam_bindings : "${b.role}" => b }
  secret_id = local.use_automatic_replication ? google_secret_manager_secret.automatic[0].id : google_secret_manager_secret.user_managed[0].id
  role      = each.value.role
  members   = each.value.members
}