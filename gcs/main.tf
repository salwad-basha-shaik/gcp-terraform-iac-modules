
# --------------------------------------------------------------
# Validation Checks
# --------------------------------------------------------------
module "validation" {
  source              = "../common/"
  labels              = var.labels
  platform            = var.platform
  environment         = var.environment
  # bucket_name         = var.bucket_name
  # storage_class       = var.storage_class
 # access_permissions  = var.access_permissions
}

# --------------------------------------------------------------
# Google Cloud Bucket Creation
# --------------------------------------------------------------

resource "google_storage_bucket" "bucket" {
  name                        = var.bucket_name
  project                     = var.project_id
  location                    = var.location
  storage_class               = var.storage_class
  uniform_bucket_level_access = var.bucket_policy_only
  force_destroy               = var.force_destroy
  public_access_prevention    = var.public_access_prevention
  labels                      = var.labels



  versioning {
    enabled = var.versioning
  }

  dynamic "retention_policy" {
    for_each = var.retention_policy == null ? [] : [var.retention_policy]
    content {
      is_locked        = retention_policy.value.is_locked
      retention_period = retention_policy.value.retention_period
    }
  }

  dynamic "encryption" {
    for_each = var.encryption == null ? [] : [var.encryption]
    content {
      default_kms_key_name = encryption.value.default_kms_key_name
    }
  }

  dynamic "website" {
    for_each = length(keys(var.website)) == 0 ? [] : [var.website]
    content {
      main_page_suffix = try(website.value.main_page_suffix, null)
      not_found_page   = try(website.value.not_found_page, null)
    }
  }

  dynamic "cors" {
    for_each = var.cors
    content {
      origin          = try(cors.value.origin, null)
      method          = try(cors.value.method, null)
      response_header = try(cors.value.response_header, null)
      max_age_seconds = try(cors.value.max_age_seconds, null)
    }
  }

  dynamic "custom_placement_config" {
    for_each = var.custom_placement_config == null ? [] : [var.custom_placement_config]
    content {
      data_locations = custom_placement_config.value.data_locations
    }
  }

  dynamic "lifecycle_rule" {
    for_each = var.lifecycle_rules
    content {
      action {
        type          = lifecycle_rule.value.action.type
        storage_class = try(lifecycle_rule.value.action.storage_class, null)
      }
      condition {
        # Required or commonly set field (example)
        # If you want to conditionally include even num_newer_versions, use a dynamic block as well!

        dynamic "age" {
          for_each = (
            lifecycle_rule.value.condition.age != null && lifecycle_rule.value.condition.age > 0
            ? [lifecycle_rule.value.condition.age]
            : []
          )
          content {
            age = age.value
          }
        }

        dynamic "created_before" {
          for_each = (
            lifecycle_rule.value.condition.created_before != null
            ? [lifecycle_rule.value.condition.created_before]
            : []
          )
          content {
            created_before = created_before.value
          }
        }

        dynamic "custom_time_before" {
          for_each = (
            lifecycle_rule.value.condition.custom_time_before != null
            ? [lifecycle_rule.value.condition.custom_time_before]
            : []
          )
          content {
            custom_time_before = custom_time_before.value
          }
        }

        dynamic "days_since_custom_time" {
          for_each = (
            lifecycle_rule.value.condition.days_since_custom_time != null
            ? [lifecycle_rule.value.condition.days_since_custom_time]
            : []
          )
          content {
            days_since_custom_time = days_since_custom_time.value
          }
        }

        dynamic "days_since_noncurrent_time" {
          for_each = (
            lifecycle_rule.value.condition.days_since_noncurrent_time != null
            ? [lifecycle_rule.value.condition.days_since_noncurrent_time]
            : []
          )
          content {
            days_since_noncurrent_time = days_since_noncurrent_time.value
          }
        }

        dynamic "matches_prefix" {
          for_each = (
            lifecycle_rule.value.condition.matches_prefix != null
            ? [lifecycle_rule.value.condition.matches_prefix]
            : []
          )
          content {
            matches_prefix = matches_prefix.value
          }
        }

        dynamic "matches_storage_class" {
          for_each = (
            lifecycle_rule.value.condition.matches_storage_class != null
            ? [lifecycle_rule.value.condition.matches_storage_class]
            : []
          )
          content {
            matches_storage_class = matches_storage_class.value
          }
        }

        dynamic "matches_suffix" {
          for_each = (
            lifecycle_rule.value.condition.matches_suffix != null
            ? [lifecycle_rule.value.condition.matches_suffix]
            : []
          )
          content {
            matches_suffix = matches_suffix.value
          }
        }

        dynamic "noncurrent_time_before" {
          for_each = (
            lifecycle_rule.value.condition.noncurrent_time_before != null
            ? [lifecycle_rule.value.condition.noncurrent_time_before]
            : []
          )
          content {
            noncurrent_time_before = noncurrent_time_before.value
          }
        }

        dynamic "num_newer_versions" {
          for_each = (
            lifecycle_rule.value.condition.num_newer_versions != null
            ? [lifecycle_rule.value.condition.num_newer_versions]
            : []
          )
          content {
            num_newer_versions = num_newer_versions.value
          }
        }

        dynamic "with_state" {
          for_each = (
            lifecycle_rule.value.condition.with_state != null
            ? [lifecycle_rule.value.condition.with_state]
            : []
          )
          content {
            with_state = with_state.value
          }
        }
      }
    }
  }


  dynamic "logging" {
    for_each = var.log_bucket == null ? [] : [var.log_bucket]
    content {
      log_bucket        = var.log_bucket
      log_object_prefix = var.log_object_prefix
    }
  }
}

# --------------------------------------------------------------
# IAM Role Bindings for the Bucket
# --------------------------------------------------------------

data "google_iam_policy" "bucket" {
  dynamic "binding" {
    for_each = var.access_permissions != null ? var.access_permissions : []
    content {
      role    = binding.value.role
      members = binding.value.members
    }
  }
}

resource "google_storage_bucket_iam_policy" "policy" {
  count       = var.access_permissions != null && length(var.access_permissions) > 0 ? 1 : 0
  bucket      = google_storage_bucket.bucket.name
  policy_data = data.google_iam_policy.bucket.policy_data
}