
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
  for_each = var.retention_policy != null ? [var.retention_policy] : []
  content {
    is_locked        = var.retention_policy.is_locked
    retention_period = var.retention_policy.retention_period
  }
}

dynamic "encryption" {
  for_each = var.encryption != null ? [var.encryption] : []
  content {
    default_kms_key_name = var.encryption.default_kms_key_name
  }
}

dynamic "website" {
  for_each = length(keys(var.website)) > 0 ? [var.website] : []
  content {
    %{ if contains(keys(var.website), "main_page_suffix") }
    main_page_suffix = var.website.main_page_suffix
    %{ endif }
    %{ if contains(keys(var.website), "not_found_page") }
    not_found_page   = var.website.not_found_page
    %{ endif }
  }
}

dynamic "cors" {
  for_each = var.cors != null ? var.cors : []
  content {
    %{ if contains(keys(cors.value), "origin") }
    origin          = cors.value.origin
    %{ endif }
    %{ if contains(keys(cors.value), "method") }
    method          = cors.value.method
    %{ endif }
    %{ if contains(keys(cors.value), "response_header") }
    response_header = cors.value.response_header
    %{ endif }
    %{ if contains(keys(cors.value), "max_age_seconds") }
    max_age_seconds = cors.value.max_age_seconds
    %{ endif }
  }
}

dynamic "custom_placement_config" {
  for_each = var.custom_placement_config != null ? [var.custom_placement_config] : []
  content {
    data_locations = var.custom_placement_config.data_locations
  }
}

dynamic "lifecycle_rule" {
  for_each = var.lifecycle_rules != null ? var.lifecycle_rules : []
  content {
    action {
      type          = lifecycle_rule.value.action.type
      %{ if contains(keys(lifecycle_rule.value.action), "storage_class") }
      storage_class = lifecycle_rule.value.action.storage_class
      %{ endif }
    }
    condition {
      %{ if contains(keys(lifecycle_rule.value.condition), "created_before") }
      created_before = lifecycle_rule.value.condition.created_before
      %{ endif }
      %{ if contains(keys(lifecycle_rule.value.condition), "with_state") }
      with_state = lifecycle_rule.value.condition.with_state
      %{ endif }
      %{ if contains(keys(lifecycle_rule.value.condition), "matches_storage_class") }
      matches_storage_class = split(",", lifecycle_rule.value.condition.matches_storage_class)
      %{ endif }
      %{ if contains(keys(lifecycle_rule.value.condition), "matches_prefix") }
      matches_prefix = split(",", lifecycle_rule.value.condition.matches_prefix)
      %{ endif }
      %{ if contains(keys(lifecycle_rule.value.condition), "matches_suffix") }
      matches_suffix = split(",", lifecycle_rule.value.condition.matches_suffix)
      %{ endif }
      %{ if lifecycle_rule.value.action.type == "Delete" && contains(["Nearline", "Coldline", "Archive"], lifecycle_rule.value.action.storage_class) }
        %{ if contains(keys(lifecycle_rule.value.condition), "num_newer_versions") }
        num_newer_versions = lifecycle_rule.value.condition.num_newer_versions
        %{ endif }
      %{ else }
        %{ if contains(keys(lifecycle_rule.value.condition), "age") }
        age = lifecycle_rule.value.condition.age
        %{ endif }
        %{ if contains(keys(lifecycle_rule.value.condition), "num_newer_versions") }
        num_newer_versions = lifecycle_rule.value.condition.num_newer_versions
        %{ endif }
      %{ endif }
      %{ if contains(keys(lifecycle_rule.value.condition), "custom_time_before") }
      custom_time_before = lifecycle_rule.value.condition.custom_time_before
      %{ endif }
      %{ if contains(keys(lifecycle_rule.value.condition), "days_since_custom_time") }
      days_since_custom_time = lifecycle_rule.value.condition.days_since_custom_time
      %{ endif }
      %{ if contains(keys(lifecycle_rule.value.condition), "days_since_noncurrent_time") }
      days_since_noncurrent_time = lifecycle_rule.value.condition.days_since_noncurrent_time
      %{ endif }
      %{ if contains(keys(lifecycle_rule.value.condition), "noncurrent_time_before") }
      noncurrent_time_before = lifecycle_rule.value.condition.noncurrent_time_before
      %{ endif }
    }
  }
}

dynamic "logging" {
  for_each = var.log_bucket != null ? [var.log_bucket] : []
  content {
    log_bucket        = var.log_bucket
    %{ if var.log_object_prefix != null }
    log_object_prefix = var.log_object_prefix
    %{ endif }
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