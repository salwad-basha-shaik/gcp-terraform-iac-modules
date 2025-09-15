
# --------------------------------------------------------------
# Validation Checks
# --------------------------------------------------------------
module "validation" {
  source              = "../common/"
  labels              = var.labels
  platform            = var.platform
  environment         = var.environment
}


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


# --------------------------------------------------------------
# IAM Role Bindings for the Secret
# --------------------------------------------------------------

# IAM Policy for the Secret
data "google_iam_policy" "secret" {
  dynamic "binding" {
    for_each = var.iam_bindings != null ? var.iam_bindings : []
    content {
      role    = binding.value.role
      members = binding.value.members
    }
  }
}

resource "google_secret_manager_secret_iam_policy" "policy" {
  count       = var.iam_bindings != null && length(var.iam_bindings) > 0 ? 1 : 0
  secret_id   = google_secret_manager_secret.main.secret_id
  project     = var.project_id
  policy_data = data.google_iam_policy.secret.policy_data
}