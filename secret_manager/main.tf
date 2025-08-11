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
    automatic {
      # No arguments inside
    }
  }

  dynamic "rotation" {
    for_each = var.rotation == null ? [] : [var.rotation]
    content {
      rotation_period    = rotation.value.rotation_period
      next_rotation_time = rotation.value.next_rotation_time
      # Do not add "topics" unless you have notifications configured
    }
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

  dynamic "rotation" {
    for_each = var.rotation == null ? [] : [var.rotation]
    content {
      rotation_period    = rotation.value.rotation_period
      next_rotation_time = rotation.value.next_rotation_time
      # Do not add "topics" unless you have notifications configured
    }
  }
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each = { for b in var.iam_bindings : "${b.role}" => b }
  secret_id = local.use_automatic_replication ? google_secret_manager_secret.automatic[0].id : google_secret_manager_secret.user_managed[0].id
  role      = each.value.role
  members   = each.value.members
}