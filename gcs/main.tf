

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
# Governance Tag Parsing & Binding (lambda/groupby removed)
# --------------------------------------------------------------
locals {
  # Convert resource_tags_map entries into structured triplets
  # Accepted key patterns:
  #   organizations/123456789012/environment
  #   folders/345678901234/app
  #   123456789012/environment        (numeric shorthand -> organizations/<id>)
  tag_triplets_raw = [
    for k, v in var.resource_tags_map : {
      original_key = k
      value_short  = v
      parts        = split("/", k)

      parent = (
        length(split("/", k)) == 3 && contains(["organizations", "folders"], element(split("/", k), 0))
          ? "${element(split("/", k), 0)}/${element(split("/", k), 1)}"
          : length(split("/", k)) == 2 && can(regex("^[0-9]+$", element(split("/", k), 0)))
            ? "organizations/${element(split("/", k), 0)}"
            : ""
      )

      key_short = (
        length(split("/", k)) == 3
          ? element(split("/", k), 2)
          : length(split("/", k)) == 2
            ? element(split("/", k), 1)
            : ""
      )
    }
  ]

  # Keep only entries with non-empty parent/key/value
  tag_triplets_valid = [
    for t in local.tag_triplets_raw :
    t if t.parent != "" && t.key_short != "" && t.value_short != ""
  ]

  # Deduplicate identical (parent|key|value) combinations (last wins)
  tag_triplets_dedup = values({
    for t in local.tag_triplets_valid :
    "${t.parent}|${t.key_short}|${t.value_short}" => t
  })

  # Build composite keys (parent|key) for grouping (manual grouping replacement for groupby)
  tag_composite_keys = toset([
    for t in local.tag_triplets_dedup :
    "${t.parent}|${t.key_short}"
  ])

  # For each composite key, collect distinct values
  tag_key_to_values = {
    for k in local.tag_composite_keys :
    k => distinct([
      for t in local.tag_triplets_dedup :
      t.value_short
      if "${t.parent}|${t.key_short}" == k
    ])
  }

  # Keys with more than one distinct value are conflicts
  tag_conflicts = [
    for k, vals in local.tag_key_to_values : k
    if length(vals) > 1
  ]

  disallowed_keys = length(var.allowed_tag_keys) == 0 ? [] : [
    for t in local.tag_triplets_dedup : t.key_short
    if !contains(var.allowed_tag_keys, t.key_short)
  ]

  disallowed_values = length(var.allowed_tag_values) == 0 ? [] : [
    for t in local.tag_triplets_dedup : t.value_short
    if !contains(var.allowed_tag_values, t.value_short)
  ]

  need_resolution = length(local.tag_triplets_dedup) > 0
}

resource "null_resource" "tag_validation" {
  lifecycle {
    precondition {
      condition     = length(local.tag_conflicts) == 0
      error_message = "Conflicting governance tag values for the same key(s): ${local.tag_conflicts}"
    }
    precondition {
      condition = alltrue([
        for t in local.tag_triplets_dedup :
        can(regex("^(organizations|folders)/[0-9]+$", t.parent))
      ])
      error_message = "Invalid parent in resource_tags_map; expected organizations/<id> or folders/<id>."
    }
    precondition {
      condition     = length(local.disallowed_keys) == 0
      error_message = "Disallowed tag keys: ${local.disallowed_keys}"
    }
    precondition {
      condition     = length(local.disallowed_values) == 0
      error_message = "Disallowed tag values: ${local.disallowed_values}"
    }
  }
}

data "google_tags_tag_key" "this" {
  for_each = local.need_resolution ? {
    for t in local.tag_triplets_dedup :
    "${t.parent}|${t.key_short}" => t
  } : {}
  parent     = each.value.parent
  short_name = each.value.key_short
}

data "google_tags_tag_value" "this" {
  for_each = local.need_resolution ? {
    for t in local.tag_triplets_dedup :
    "${t.parent}|${t.key_short}|${t.value_short}" => t
  } : {}
  parent     = data.google_tags_tag_key.this["${each.value.parent}|${each.value.key_short}"].name
  short_name = each.value.value_short
}

locals {
  resolved_tag_value_ids = [
    for v in data.google_tags_tag_value.this : v.name
  ]

  all_tag_value_ids = distinct(concat(
    local.resolved_tag_value_ids,
    var.direct_tag_value_ids
  ))
}

resource "google_tags_tag_binding" "bucket" {
  for_each = length(local.all_tag_value_ids) > 0 ? toset(local.all_tag_value_ids) : toset([])
  parent    = "//storage.googleapis.com/projects/_/buckets/${google_storage_bucket.bucket.name}"
  tag_value = each.value
}

# --------------------------------------------------------------
# Optional Outputs
# --------------------------------------------------------------
output "governance_tag_conflicts" {
  value       = local.tag_conflicts
  description = "List of conflicting tag keys (parent|key) if any."
}

output "resolved_tag_value_ids" {
  value       = local.resolved_tag_value_ids
  description = "Tag value IDs resolved from resource_tags_map."
}

output "all_tag_value_ids" {
  value       = local.all_tag_value_ids
  description = "All tag value IDs bound (resolved + direct_tag_value_ids)."
}