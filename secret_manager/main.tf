resource "google_secret_manager_secret" "main" {
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    dynamic "auto" {
      for_each = var.replication_type == "auto" ? [1] : []
      content {}
    }
    dynamic "user_managed" {
      for_each = var.replication_type == "user_managed" ? [1] : []
      content {
        dynamic "replicas" {
          for_each = var.user_managed_locations
          content {
            location = replicas.value
          }
        }
      }
    }
  }

  dynamic "rotation" {
    for_each = (var.rotation_period != null && var.next_rotation_time != null) ? [1] : []
    content {
      rotation_period    = var.rotation_period
      next_rotation_time = var.next_rotation_time
    }
  }

  dynamic "topics" {
    for_each = var.pubsub_topics
    content {
      name = topics.value
    }
  }
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each = { for b in var.iam_bindings : b.role => b }
  secret_id = google_secret_manager_secret.main.id
  role      = each.value.role
  members   = each.value.members
}