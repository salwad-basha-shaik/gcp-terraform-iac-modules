
locals {
  sanitized_lifecycle_rules = [
    for rule in var.lifecycle_rules : {
      action = rule.action
      condition = merge(
        lookup(rule.condition, "age", null) != null ? { age = lookup(rule.condition, "age", null) } : {},
        lookup(rule.condition, "created_before", null) != null && length(trimspace(lookup(rule.condition, "created_before", ""))) > 0 ? { created_before = lookup(rule.condition, "created_before", "") } : {},
        lookup(rule.condition, "custom_time_before", null) != null && length(trimspace(lookup(rule.condition, "custom_time_before", ""))) > 0 ? { custom_time_before = lookup(rule.condition, "custom_time_before", "") } : {},
        lookup(rule.condition, "days_since_custom_time", null) != null ? { days_since_custom_time = lookup(rule.condition, "days_since_custom_time", null) } : {},
        lookup(rule.condition, "days_since_noncurrent_time", null) != null ? { days_since_noncurrent_time = lookup(rule.condition, "days_since_noncurrent_time", null) } : {},
        lookup(rule.condition, "matches_prefix", null) != null && length(lookup(rule.condition, "matches_prefix", [])) > 0 ? { matches_prefix = lookup(rule.condition, "matches_prefix", []) } : {},
        lookup(rule.condition, "matches_storage_class", null) != null && length(lookup(rule.condition, "matches_storage_class", [])) > 0 ? { matches_storage_class = lookup(rule.condition, "matches_storage_class", []) } : {},
        lookup(rule.condition, "matches_suffix", null) != null && length(lookup(rule.condition, "matches_suffix", [])) > 0 ? { matches_suffix = lookup(rule.condition, "matches_suffix", []) } : {},
        lookup(rule.condition, "noncurrent_time_before", null) != null && length(trimspace(lookup(rule.condition, "noncurrent_time_before", ""))) > 0 ? { noncurrent_time_before = lookup(rule.condition, "noncurrent_time_before", "") } : {},
        lookup(rule.condition, "num_newer_versions", null) != null ? { num_newer_versions = lookup(rule.condition, "num_newer_versions", null) } : {},
        lookup(rule.condition, "with_state", null) != null && length(trimspace(lookup(rule.condition, "with_state", ""))) > 0 ? { with_state = lookup(rule.condition, "with_state", "") } : {}
      )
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
  for_each = local.sanitized_lifecycle_rules
  content {
    action {
      type          = lifecycle_rule.value.action.type
      storage_class = try(lifecycle_rule.value.action.storage_class, null)
    }
    condition {
      age                        = lookup(lifecycle_rule.value.condition, "age", null)
      created_before             = lookup(lifecycle_rule.value.condition, "created_before", null)
      custom_time_before         = lookup(lifecycle_rule.value.condition, "custom_time_before", null)
      days_since_custom_time     = lookup(lifecycle_rule.value.condition, "days_since_custom_time", null)
      days_since_noncurrent_time = lookup(lifecycle_rule.value.condition, "days_since_noncurrent_time", null)
      matches_prefix             = lookup(lifecycle_rule.value.condition, "matches_prefix", null)
      matches_storage_class      = lookup(lifecycle_rule.value.condition, "matches_storage_class", null)
      matches_suffix             = lookup(lifecycle_rule.value.condition, "matches_suffix", null)
      noncurrent_time_before     = lookup(lifecycle_rule.value.condition, "noncurrent_time_before", null)
      num_newer_versions         = lookup(lifecycle_rule.value.condition, "num_newer_versions", null)
      with_state                 = lookup(lifecycle_rule.value.condition, "with_state", null)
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