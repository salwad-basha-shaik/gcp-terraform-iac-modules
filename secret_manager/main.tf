locals {
  use_automatic_replication = try(var.replication.automatic, false)
  user_managed_replicas     = try(var.replication.userManaged.replicas, [])
}

resource "google_secret_manager_secret" "this" {
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    automatic    = local.use_automatic_replication ? true : null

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

  dynamic "rotation" {
    for_each = var.rotation == null ? [] : [var.rotation]
    content {
      rotation_period    = rotation.value.rotation_period
      next_rotation_time = rotation.value.next_rotation_time
      # If you want to support notification topics, add here
      # topics = rotation.value.topics
    }
  }
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each  = { for b in var.iam_bindings : "${b.role}" => b }
  secret_id = google_secret_manager_secret.this.id
  role      = each.value.role
  members   = each.value.members
}