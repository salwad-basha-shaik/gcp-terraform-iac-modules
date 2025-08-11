resource "google_secret_manager_secret" "this" {
  secret_id = var.secret_id
  project   = var.project_id
  labels    = var.labels

  replication {
    automatic = var.replication_type == "automatic" ? true : null

    dynamic "user_managed" {
      for_each = var.replication_type == "user_managed" ? [true] : []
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
    for_each = var.rotation == null ? [] : [var.rotation]
    content {
      rotation_period    = rotation.value.rotation_period
      next_rotation_time = rotation.value.next_rotation_time
    }
  }
}

resource "google_secret_manager_secret_iam_binding" "binding" {
  for_each = { for b in var.iam_bindings : "${b.role}" => b }
  secret_id = google_secret_manager_secret.this.id
  role      = each.value.role
  members   = each.value.members
}

# Expiration: Not supported by Terraform resource as of now.
# Notification: Not supported by Terraform resource as of now.
# If needed, these must be set using gcloud CLI, API, or manually in Google Cloud Console.