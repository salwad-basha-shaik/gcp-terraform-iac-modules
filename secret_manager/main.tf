resource "google_secret_manager_secret" "this" {
  secret_id  = var.secret_id
  project    = var.project_id
  labels     = var.labels

  dynamic "replication" {
    for_each = var.replication == null ? [] : [var.replication]
    content {
      automatic   = lookup(replication.value, "automatic", null)
      user_managed = lookup(replication.value, "userManaged", null)
    }
  }

  dynamic "rotation" {
    for_each = var.rotation == null ? [] : [var.rotation]
    content {
      rotation_period    = rotation.value.rotation_period
      next_rotation_time = rotation.value.next_rotation_time
    }
  }

  dynamic "expiration" {
    for_each = var.expiration == null ? [] : [var.expiration]
    content {
      expire_time = expiration.value.expire_time
    }
  }
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each = { for b in var.iam_bindings : "${b.role}" => b }
  secret_id = google_secret_manager_secret.this.id
  role      = each.value.role
  members   = each.value.members
}

resource "google_secret_manager_secret_notification" "notification" {
  count      = var.notifications == null ? 0 : length(var.notifications.pubsub_topics)
  secret     = google_secret_manager_secret.this.id
  topic      = var.notifications.pubsub_topics[count.index]
}

# Delayed destroy is only relevant for secret versions; you would configure it as part of version management,
# which would typically be handled when you create versions.

# Tags and annotations: GCP tags and annotations are not natively supported on secrets as of now in the Terraform provider.
# You can store tags/annotations as labels or in an external resource if needed.