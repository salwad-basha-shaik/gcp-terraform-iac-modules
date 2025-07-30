# --------------------------------------------------------------
# Validation Checks (per bucket)
# --------------------------------------------------------------
module "validation" {
  source      = "../common/"
  for_each    = { for b in var.buckets : b.bucket_name => b }
  labels      = each.value.labels
  platform    = (
    lookup(each.value, "platform", null) != null
    ? each.value.platform
    : (
        lookup(each.value.labels, "platform", null) != null
        ? each.value.labels["platform"]
        : var.platform
      )
  )
  environment = (
    lookup(each.value, "environment", null) != null
    ? each.value.environment
    : (
        lookup(each.value.labels, "environment", null) != null
        ? each.value.labels["environment"]
        : var.environment
      )
  )
  bucket_name = each.value.bucket_name
}

# --------------------------------------------------------------
# Google Cloud Bucket Creation (multiple buckets)
# --------------------------------------------------------------

resource "google_storage_bucket" "bucket" {
  for_each                    = { for b in var.buckets : b.bucket_name => b }

  name                        = each.value.bucket_name
  project                     = var.project_id
  location                    = each.value.location
  storage_class               = each.value.storage_class
  uniform_bucket_level_access = lookup(each.value, "uniform_bucket_level_access", true)
  force_destroy               = lookup(each.value, "force_destroy", false)
  public_access_prevention    = each.value.public_access_prevention

  labels = merge(each.value.labels, {
    environment = (
      lookup(each.value, "environment", null) != null
      ? each.value.environment
      : (
          lookup(each.value.labels, "environment", null) != null
          ? each.value.labels["environment"]
          : var.environment
        )
    )
  })

  versioning {
    enabled = each.value.versioning
  }

  dynamic "retention_policy" {
    for_each = (lookup(each.value, "retention_policy", null) == null ? [] : [each.value.retention_policy])
    content {
      is_locked        = retention_policy.value.is_locked
      retention_period = retention_policy.value.retention_period
    }
  }

  dynamic "encryption" {
    for_each = (lookup(each.value, "encryption", null) == null ? [] : [each.value.encryption])
    content {
      default_kms_key_name = encryption.value.default_kms_key_name
    }
  }

  dynamic "website" {
   for_each = (
     lookup(each.value, "website", null) != null &&
     (
      lookup(each.value.website, "main_page_suffix", null) != null ||
      lookup(each.value.website, "not_found_page", null) != null
    )
    ? [each.value.website]
    : []
  )
  content {
    main_page_suffix = lookup(website.value, "main_page_suffix", null)
    not_found_page   = lookup(website.value, "not_found_page", null)
  }
}

  dynamic "cors" {
    for_each = each.value.cors != null ? each.value.cors : []
    content {
      origin          = try(cors.value.origin, null)
      method          = try(cors.value.method, null)
      response_header = try(cors.value.response_header, null)
      max_age_seconds = try(cors.value.max_age_seconds, null)
    }
  }

  dynamic "custom_placement_config" {
    for_each = (lookup(each.value, "custom_placement_config", null) == null ? [] : [each.value.custom_placement_config])
    content {
      data_locations = custom_placement_config.value.data_locations
    }
  }

  dynamic "lifecycle_rule" {
    for_each = (lookup(each.value, "lifecycle_rules", null) == null ? [] : each.value.lifecycle_rules)
    content {
      action {
        type          = lifecycle_rule.value.action.type
        storage_class = try(lifecycle_rule.value.action.storage_class, null)
      }
      condition {
        age                        = try(lifecycle_rule.value.condition.age, null)
        created_before             = try(lifecycle_rule.value.condition.created_before, null)
        with_state                 = try(lifecycle_rule.value.condition.with_state, null)
        matches_storage_class      = (
          try(lifecycle_rule.value.condition.matches_storage_class, null) == null
          ? null
          : (
              can(length(lifecycle_rule.value.condition.matches_storage_class))
              ? lifecycle_rule.value.condition.matches_storage_class
              : [lifecycle_rule.value.condition.matches_storage_class]
            )
        )
        matches_prefix             = (
          try(lifecycle_rule.value.condition.matches_prefix, null) == null
          ? null
          : (
              can(length(lifecycle_rule.value.condition.matches_prefix))
              ? lifecycle_rule.value.condition.matches_prefix
              : [lifecycle_rule.value.condition.matches_prefix]
            )
        )
        matches_suffix             = (
          try(lifecycle_rule.value.condition.matches_suffix, null) == null
          ? null
          : (
              can(length(lifecycle_rule.value.condition.matches_suffix))
              ? lifecycle_rule.value.condition.matches_suffix
              : [lifecycle_rule.value.condition.matches_suffix]
            )
        )
        num_newer_versions         = try(lifecycle_rule.value.condition.num_newer_versions, null)
        custom_time_before         = try(lifecycle_rule.value.condition.custom_time_before, null)
        days_since_custom_time     = try(lifecycle_rule.value.condition.days_since_custom_time, null)
        days_since_noncurrent_time = try(lifecycle_rule.value.condition.days_since_noncurrent_time, null)
        noncurrent_time_before     = try(lifecycle_rule.value.condition.noncurrent_time_before, null)
      }
    }
  }

  dynamic "logging" {
    for_each = (lookup(each.value, "log_bucket", null) == null ? [] : [each.value.log_bucket])
    content {
      log_bucket        = each.value.log_bucket
      log_object_prefix = lookup(each.value, "log_object_prefix", null)
    }
  }
}

# --------------------------------------------------------------
# IAM Role Bindings for the Bucket (multiple buckets/roles)
# --------------------------------------------------------------

locals {
  all_iam_bindings = flatten([
    for bucket in var.buckets : [
      for binding in lookup(bucket, "iam_bindings", []) : {
        bucket_name = bucket.bucket_name
        role        = binding.role
        members     = binding.members
      }
    ]
  ])
}

resource "google_storage_bucket_iam_binding" "bindings" {
  for_each = {
    for binding in local.all_iam_bindings : "${binding.bucket_name}-${binding.role}" => binding
  }
  bucket  = google_storage_bucket.bucket[each.value.bucket_name].name
  role    = each.value.role
  members = each.value.members
}

