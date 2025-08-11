resource "google_secret_manager_secret" "main" {
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    auto {}
  }

  # Optional: Secret rotation
  dynamic "rotation" {
    for_each = (var.rotation_period != null && var.next_rotation_time != null) ? [1] : []
    content {
      rotation_period    = var.rotation_period
      next_rotation_time = var.next_rotation_time
    }
  }

  # Optional: Pub/Sub notifications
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