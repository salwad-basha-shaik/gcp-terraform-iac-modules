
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


// ...existing code above...
variable "lifecycle_rules" {
  description = "Lifecycle rules. Each rule must have at least one valid condition. SetStorageClass requires storage_class. with_state must be LIVE or ARCHIVED if set."
  type = list(object({
    action = object({
      type          = string
      storage_class = optional(string)
    })
    condition = object({
      age                        = optional(number)
      created_before             = optional(string)
      with_state                 = optional(string)
      num_newer_versions         = optional(number)
      custom_time_before         = optional(string)
      days_since_custom_time     = optional(number)
      days_since_noncurrent_time = optional(number)
      noncurrent_time_before     = optional(string)
      matches_storage_class      = optional(string)
      matches_prefix             = optional(string)
      matches_suffix             = optional(string)
    })
  }))
  default  = []
  nullable = false

  validation {
    condition = alltrue([
      for r in var.lifecycle_rules :
      (
        length([
          for k, v in r.condition :
          k
          if (
            (
              contains([
                "age","num_newer_versions",
                "days_since_noncurrent_time","days_since_custom_time"
              ], k) && try(tonumber(v), 0) > 0
            )
            ||
            (
              contains([
                "created_before","custom_time_before",
                "noncurrent_time_before","with_state",
                "matches_storage_class","matches_prefix","matches_suffix"
              ], k) && try(length(trimspace(v)) > 0, false)
            )
          )
        ]) > 0
      )
      &&
      (r.action.type != "SetStorageClass" || try(length(trimspace(r.action.storage_class)) > 0, false))
      &&
      (!can(r.condition.with_state) || try(contains(["LIVE","ARCHIVED"], upper(trimspace(r.condition.with_state))), false))
    ])
    error_message = "Each lifecycle rule needs at least one valid condition; SetStorageClass requires storage_class; with_state must be LIVE or ARCHIVED."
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