locals {
  effective_bucket_name = coalesce(var.bucket_name, "auto-bkt-${random_id.bucket_suffix.hex}")

  # Normalize lifecycle rules (all optional)
  _raw_rules = var.lifecycle_rules

  # Convert optional(rule.action) and optional(rule.condition) into maps for iteration
  _normalized_rules = [
    for r in local._raw_rules : {
      action = coalesce(r.action, {})
      condition = coalesce(r.condition, {})
    }
  ]

  # Sanitization: drop null / blank-string / empty list values in condition
  sanitized_lifecycle_rules = [
    for r in local._normalized_rules : {
      action = {
        # Only keep keys if set
        type          = coalesce(r.action.type, "Delete")
        storage_class = try(r.action.storage_class, null)
      }
      condition = {
        for k, v in r.condition :
        k => v
        if v != null
          &&
          ( !(can(trimspace(v))) || trimspace(v) != "" )
          &&
          ( !(can(length(v))) || length(v) > 0 )
      }
    }
  ]

  # (Optional) drop storage_class if action.type != SetStorageClass
  lifecycle_rules_final = [
    for r in local.sanitized_lifecycle_rules : {
      action = {
        type          = r.action.type
        storage_class = r.action.type == "SetStorageClass" ? r.action.storage_class : null
      }
      condition = r.condition
    }
  ]
}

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
    for_each = local.lifecycle_rules_final
    content {
      action {
        type          = lifecycle_rule.value.action.type
        storage_class = lifecycle_rule.value.action.type == "SetStorageClass" ? lifecycle_rule.value.action.storage_class : null
      }
      # Keep only the attributes you care about; everything is optional
      condition {
        age                        = try(lifecycle_rule.value.condition.age, null)
        created_before             = try(lifecycle_rule.value.condition.created_before, null)
        custom_time_before         = try(lifecycle_rule.value.condition.custom_time_before, null)
        days_since_custom_time     = try(lifecycle_rule.value.condition.days_since_custom_time, null)
        days_since_noncurrent_time = try(lifecycle_rule.value.condition.days_since_noncurrent_time, null)
        matches_prefix             = try(lifecycle_rule.value.condition.matches_prefix, null)
        matches_storage_class      = try(lifecycle_rule.value.condition.matches_storage_class, null)
        matches_suffix             = try(lifecycle_rule.value.condition.matches_suffix, null)
        noncurrent_time_before     = try(lifecycle_rule.value.condition.noncurrent_time_before, null)
        num_newer_versions         = try(lifecycle_rule.value.condition.num_newer_versions, null)
        with_state                 = try(lifecycle_rule.value.condition.with_state, null)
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