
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


# Fail fast if a Delete / SetStorageClass rule has missing / null / zero age
precondition {
  condition = length([
    for r in var.lifecycle_rules :
    r
    if contains(["Delete","SetStorageClass"], r.action.type) &&
       (!can(r.condition.age) || try(r.condition.age, 0) <= 0)
  ]) == 0
  error_message = "Lifecycle rule error: actions Delete/SetStorageClass must have condition.age > 0 (not blank/null/0)."
}

dynamic "lifecycle_rule" {
  # Only keep rules that are valid (precondition already enforces required age)
  for_each = [
    for r in var.lifecycle_rules : r
    if (
      # For Delete / SetStorageClass we already validated age > 0
      (contains(["Delete","SetStorageClass"], r.action.type) ? try(r.condition.age, 0) > 0 : true)
      ||
      # Or any other rule that supplies at least one meaningful field
      try(length(trimspace(r.condition.created_before)) > 0, false) ||
      try(length(trimspace(r.condition.with_state)) > 0, false) ||
      try(r.condition.num_newer_versions, 0) > 0 ||
      try(length(trimspace(r.condition.custom_time_before)) > 0, false) ||
      try(r.condition.days_since_custom_time, 0) > 0 ||
      try(r.condition.days_since_noncurrent_time, 0) > 0 ||
      try(length(trimspace(r.condition.noncurrent_time_before)) > 0, false) ||
      try(length(trimspace(r.condition.matches_storage_class)) > 0, false) ||
      try(length(trimspace(r.condition.matches_prefix)) > 0, false) ||
      try(length(trimspace(r.condition.matches_suffix)) > 0, false)
    )
  ]

  content {
    action {
      type          = lifecycle_rule.value.action.type
      storage_class = try(lifecycle_rule.value.action.storage_class, null)
    }
    condition {
      age                        = try(lifecycle_rule.value.condition.age > 0 ? lifecycle_rule.value.condition.age : null, null)
      created_before             = try(length(trimspace(lifecycle_rule.value.condition.created_before)) > 0 ? lifecycle_rule.value.condition.created_before : null, null)
      with_state                 = try(length(trimspace(lifecycle_rule.value.condition.with_state)) > 0 ? lifecycle_rule.value.condition.with_state : null, null)
      num_newer_versions         = try(lifecycle_rule.value.condition.num_newer_versions > 0 ? lifecycle_rule.value.condition.num_newer_versions : null, null)
      custom_time_before         = try(length(trimspace(lifecycle_rule.value.condition.custom_time_before)) > 0 ? lifecycle_rule.value.condition.custom_time_before : null, null)
      days_since_custom_time     = try(lifecycle_rule.value.condition.days_since_custom_time > 0 ? lifecycle_rule.value.condition.days_since_custom_time : null, null)
      days_since_noncurrent_time = try(lifecycle_rule.value.condition.days_since_noncurrent_time > 0 ? lifecycle_rule.value.condition.days_since_noncurrent_time : null, null)
      noncurrent_time_before     = try(length(trimspace(lifecycle_rule.value.condition.noncurrent_time_before)) > 0 ? lifecycle_rule.value.condition.noncurrent_time_before : null, null)

      matches_storage_class = try(
        length(trimspace(lifecycle_rule.value.condition.matches_storage_class)) > 0 ?
          [for v in split(",", lifecycle_rule.value.condition.matches_storage_class) : trimspace(v) if trimspace(v) != ""] :
          null,
        null
      )
      matches_prefix = try(
        length(trimspace(lifecycle_rule.value.condition.matches_prefix)) > 0 ?
          [for v in split(",", lifecycle_rule.value.condition.matches_prefix) : trimspace(v) if trimspace(v) != ""] :
          null,
        null
      )
      matches_suffix = try(
        length(trimspace(lifecycle_rule.value.condition.matches_suffix)) > 0 ?
          [for v in split(",", lifecycle_rule.value.condition.matches_suffix) : trimspace(v) if trimspace(v) != ""] :
          null,
        null
      )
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