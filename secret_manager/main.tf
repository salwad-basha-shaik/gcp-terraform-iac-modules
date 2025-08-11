resource "google_secret_manager_secret" "main" {
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    auto {}
  }

  # Rotation block
  dynamic "rotation" {
    for_each = var.rotation != null ? [var.rotation] : []
    content {
      rotation_period    = rotation.value.rotation_period
      next_rotation_time = rotation.value.next_rotation_time
    }
  }

  # Notification block
  dynamic "topics" {
    for_each = var.pubsub_topics != null ? var.pubsub_topics : []
    content {
      name = topics.value
    }
  }

  # Expiration block
  dynamic "expiration" {
    for_each = var.expiration != null ? [var.expiration] : []
    content {
      expire_time = expiration.value.expire_time
    }
  }

  # Delayed Destroy block
  dynamic "destroy_scheduled_duration" {
    for_each = var.delayed_destroy != null ? [var.delayed_destroy] : []
    content {
      duration = destroy_scheduled_duration.value.duration
    }
  }

  # Tags and annotations (as labels and annotations)
  # Note: Secret Manager API does not support tags/annotations natively, but you can use labels.
  # For annotations, you may use labels or keep as metadata elsewhere.
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each = { for b in var.iam_bindings : b.role => b }
  secret_id = google_secret_manager_secret.main.id
  role      = each.value.role
  members   = each.value.members
}