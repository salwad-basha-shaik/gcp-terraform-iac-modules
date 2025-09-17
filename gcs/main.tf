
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

  labels = merge(var.labels, {
    environment = var.environment
  })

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

#  dynamic "lifecycle_rule" {
#    for_each = var.lifecycle_rules
#    content {
#      action {
#        type          = lifecycle_rule.value.action.type
#        storage_class = try(lifecycle_rule.value.action.storage_class, null)
#      }
#      condition {
#        age                        = try(lifecycle_rule.value.condition.age, null)
#        created_before             = try(lifecycle_rule.value.condition.created_before, null)
#        with_state                 = try(lifecycle_rule.value.condition.with_state, null)
#        matches_storage_class      = try(split(",", lifecycle_rule.value.condition.matches_storage_class), null)
#        matches_prefix             = try(split(",", lifecycle_rule.value.condition.matches_prefix), null)
#        matches_suffix             = try(split(",", lifecycle_rule.value.condition.matches_suffix), null)
#        num_newer_versions         = try(lifecycle_rule.value.condition.num_newer_versions, null)
#        custom_time_before         = try(lifecycle_rule.value.condition.custom_time_before, null)
#        days_since_custom_time     = try(lifecycle_rule.value.condition.days_since_custom_time, null)
#        days_since_noncurrent_time = try(lifecycle_rule.value.condition.days_since_noncurrent_time, null)
#        noncurrent_time_before     = try(lifecycle_rule.value.condition.noncurrent_time_before, null)
#      }
#    }
#  }


dynamic "lifecycle_rule" {
  for_each = var.lifecycle_rules
  content {
    action {
      type          = lifecycle_rule.value.action.type
      storage_class = try(lifecycle_rule.value.action.storage_class, null)
    }
    condition {
      # Only set non-null values to avoid unintended 0 values
      age                        = lookup(lifecycle_rule.value.condition, "age", null)
      created_before             = lookup(lifecycle_rule.value.condition, "created_before", null)
      with_state                 = lookup(lifecycle_rule.value.condition, "with_state", null)
      num_newer_versions         = lookup(lifecycle_rule.value.condition, "num_newer_versions", null)
      custom_time_before         = lookup(lifecycle_rule.value.condition, "custom_time_before", null)
      days_since_custom_time     = lookup(lifecycle_rule.value.condition, "days_since_custom_time", null)
      days_since_noncurrent_time = lookup(lifecycle_rule.value.condition, "days_since_noncurrent_time", null)
      noncurrent_time_before     = lookup(lifecycle_rule.value.condition, "noncurrent_time_before", null)
      
      matches_storage_class = lookup(lifecycle_rule.value.condition, "matches_storage_class", null) != null ? split(",", lifecycle_rule.value.condition.matches_storage_class) : null
      matches_prefix        = lookup(lifecycle_rule.value.condition, "matches_prefix", null) != null ? split(",", lifecycle_rule.value.condition.matches_prefix) : null
      matches_suffix        = lookup(lifecycle_rule.value.condition, "matches_suffix", null) != null ? split(",", lifecycle_rule.value.condition.matches_suffix) : null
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

resource "google_storage_bucket_iam_binding" "bindings" {
  for_each = {
    for binding in var.iam_bindings : binding.role => binding
  }

  bucket = google_storage_bucket.bucket.name
  role   = each.value.role
  members = each.value.members
}