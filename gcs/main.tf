

# --------------------------------------------------------------
# Validation Checks
# --------------------------------------------------------------
module "validation" {
  source              = "../common/"
  labels              = var.labels
  platform            = var.platform
  environment         = var.environment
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
    for_each = setunion(var.lifecycle_rules, lookup(var.bucket_lifecycle_rules, var.bucket_name, toset([])))
    content {
      action {
        type          = lifecycle_rule.value.action.type
        storage_class = lookup(lifecycle_rule.value.action, "storage_class", null)
      }
      condition {
        age                        = lookup(lifecycle_rule.value.condition, "age", null)
        send_age_if_zero           = lookup(lifecycle_rule.value.condition, "send_age_if_zero", null)
        created_before             = lookup(lifecycle_rule.value.condition, "created_before", null)
        with_state                 = lookup(lifecycle_rule.value.condition, "with_state", null)
        matches_storage_class      = lifecycle_rule.value.condition["matches_storage_class"] != null ? split(",", lifecycle_rule.value.condition["matches_storage_class"]) : null
        matches_prefix             = lifecycle_rule.value.condition["matches_prefix"] != null ? split(",", lifecycle_rule.value.condition["matches_prefix"]) : null
        matches_suffix             = lifecycle_rule.value.condition["matches_suffix"] != null ? split(",", lifecycle_rule.value.condition["matches_suffix"]) : null
        num_newer_versions         = lookup(lifecycle_rule.value.condition, "num_newer_versions", null)
        custom_time_before         = lookup(lifecycle_rule.value.condition, "custom_time_before", null)
        days_since_custom_time     = lookup(lifecycle_rule.value.condition, "days_since_custom_time", null)
        days_since_noncurrent_time = lookup(lifecycle_rule.value.condition, "days_since_noncurrent_time", null)
        noncurrent_time_before     = lookup(lifecycle_rule.value.condition, "noncurrent_time_before", null)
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

 dynamic "soft_delete_policy" {
   for_each = var.soft_delete_policy == null ? [] : [var.soft_delete_policy]
   content {
     retention_duration_seconds = soft_delete_policy.value.retention_duration_seconds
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


# --------------------------------------------------------------
# IAM Role Bindings for the Bucket
# --------------------------------------------------------------

# 2. Parse & normalize shorthand map into triplets
locals {
  raw_triplets = [
    for k, v in var.resource_tags_map : {
      original_key = k
      value_short  = v
      parts        = split("/", k)
      key_parent = (
        length(local.parts) == 3 && contains(["organizations","folders"], local.parts[0])
          ? "${local.parts[0]}/${local.parts[1]}"
          : length(local.parts) == 2 && can(regex("^[0-9]+$", local.parts[0]))
            ? "organizations/${local.parts[0]}"
            : ""
      )
      key_short = (
        length(local.parts) == 3
          ? local.parts[2]
          : length(local.parts) == 2
            ? local.parts[1]
            : ""
      )
    }
  ]

  valid_triplets = [
    for t in local.raw_triplets : t
    if t.key_parent != "" && t.key_short != "" && t.value_short != ""
  ]

  # Deduplicate identical (parent,key,value)
  dedup_map = {
    for t in local.valid_triplets :
    "${t.key_parent}|${t.key_short}|${t.value_short}" => t
  }
  triplets = values(local.dedup_map)

  # Detect conflicts: same parent/key with multiple values
  key_to_values = {
    for group_key, group_items in groupby(local.triplets, t -> "${t.key_parent}|${t.key_short}") :
    group_key => distinct([for gi in group_items : gi.value_short])
  }
  conflicting_keys = [
    for k, vals in local.key_to_values : k if length(vals) > 1
  ]

  # Validation: if allowlists set
  disallowed_keys = length(var.allowed_tag_keys) == 0 ? [] : [
    for t in local.triplets : t.key_short
    if !contains(var.allowed_tag_keys, t.key_short)
  ]
  disallowed_values = length(var.allowed_tag_values) == 0 ? [] : [
    for t in local.triplets : t.value_short
    if !contains(var.allowed_tag_values, t.value_short)
  ]

  # Only proceed with lookups for short-name triplets.
  need_resolution = length(local.triplets) > 0
}

# 3. Validation resource (fails fast)
resource "null_resource" "validate" {
  lifecycle {
    precondition {
      condition     = length(local.conflicting_keys) == 0
      error_message = "Multiple different values specified for same tag key(s): ${local.conflicting_keys}"
    }
    precondition {
      condition = alltrue([
        for t in local.triplets :
        can(regex("^(organizations|folders)/[0-9]+$", t.key_parent))
      ])
      error_message = "Invalid parent in resource_tags_map; must be organizations/<id> or folders/<id> (numeric IDs)."
    }
    precondition {
      condition     = length(local.disallowed_keys) == 0
      error_message = "Disallowed tag keys detected: ${local.disallowed_keys}"
    }
    precondition {
      condition     = length(local.disallowed_values) == 0
      error_message = "Disallowed tag values detected: ${local.disallowed_values}"
    }
  }
}

# 4. Resolve Tag Keys
data "google_tags_tag_key" "keys" {
  for_each = local.need_resolution ? {
    for t in local.triplets : "${t.key_parent}|${t.key_short}" => t
  } : {}
  parent     = each.value.key_parent
  short_name = each.value.key_short
}

# 5. Resolve Tag Values (normalize parent – provider sometimes returns numeric ID)
data "google_tags_tag_value" "values" {
  for_each = local.need_resolution ? {
    for t in local.triplets :
    "${t.key_parent}|${t.key_short}|${t.value_short}" => t
  } : {}
  parent = (
    startswith(data.google_tags_tag_key.keys["${each.value.key_parent}|${each.value.key_short}"].name, "tagKeys/")
      ? data.google_tags_tag_key.keys["${each.value.key_parent}|${each.value.key_short}"].name
      : "tagKeys/${data.google_tags_tag_key.keys["${each.value.key_parent}|${each.value.key_short}"].name}"
  )
  short_name = each.value.value_short
}

locals {
  resolved_tag_value_names = [
    for v in data.google_tags_tag_value.values : v.name
  ]

  # Combine with any direct tagValue IDs
  all_tag_values = distinct(concat(
    local.resolved_tag_value_names,
    var.direct_tag_value_ids
  ))
}

# 6. Bind governance tags (bucket-level direct tags)
resource "google_tags_tag_binding" "bindings" {
  provider = var.use_beta_provider ? google-beta : google
  for_each = toset(local.all_tag_values)

  parent    = "//storage.googleapis.com/projects/_/buckets/${google_storage_bucket.this.name}"
  tag_value = each.value
}