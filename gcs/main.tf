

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

# Resolve Tag Keys (inline parsing)
data "google_tags_tag_key" "keys" {
  for_each = {
    for k, v in var.resource_tags_map :
    format(
      "%s|%s",
      (
        length(split("/", k)) == 3 && (
          startswith(k,"organizations/") || startswith(k,"folders/")
        )
          ? "${element(split("/",k),0)}/${element(split("/",k),1)}"
          : length(split("/",k)) == 2 && can(regex("^[0-9]+$", element(split("/",k),0)))
            ? "organizations/${element(split("/",k),0)}"
            : ""
      ),
      (
        length(split("/",k)) == 3
          ? element(split("/",k),2)
          : length(split("/",k)) == 2
            ? element(split("/",k),1)
            : ""
      )
    ) => {
      parent = (
        length(split("/", k)) == 3 && (
          startswith(k,"organizations/") || startswith(k,"folders/")
        )
          ? "${element(split("/",k),0)}/${element(split("/",k),1)}"
          : length(split("/",k)) == 2 && can(regex("^[0-9]+$", element(split("/",k),0)))
            ? "organizations/${element(split("/",k),0)}"
            : ""
      )
      key_short = (
        length(split("/",k)) == 3
          ? element(split("/",k),2)
          : length(split("/",k)) == 2
            ? element(split("/",k),1)
            : ""
      )
    }
    if (
      (
        length(split("/", k)) == 3 &&
        (startswith(k,"organizations/") || startswith(k,"folders/"))
      ) ||
      (
        length(split("/", k)) == 2 &&
        can(regex("^[0-9]+$", element(split("/",k),0)))
      )
    )
  }

  parent     = each.value.parent
  short_name = each.value.key_short
}

# Resolve Tag Values
data "google_tags_tag_value" "values" {
  for_each = {
    for k, v in var.resource_tags_map :
    format(
      "%s|%s|%s",
      (
        length(split("/", k)) == 3 && (
          startswith(k,"organizations/") || startswith(k,"folders/")
        )
          ? "${element(split("/",k),0)}/${element(split("/",k),1)}"
          : length(split("/",k)) == 2 && can(regex("^[0-9]+$", element(split("/",k),0)))
            ? "organizations/${element(split("/",k),0)}"
            : ""
      ),
      (
        length(split("/",k)) == 3
          ? element(split("/",k),2)
          : length(split("/",k)) == 2
            ? element(split("/",k),1)
            : ""
      ),
      v
    ) => {
      parent_key = format(
        "%s|%s",
        (
          length(split("/", k)) == 3 && (
            startswith(k,"organizations/") || startswith(k,"folders/")
          )
            ? "${element(split("/",k),0)}/${element(split("/",k),1)}"
            : length(split("/",k)) == 2 && can(regex("^[0-9]+$", element(split("/",k),0)))
              ? "organizations/${element(split("/",k),0)}"
              : ""
        ),
        (
          length(split("/",k)) == 3
            ? element(split("/",k),2)
            : length(split("/",k)) == 2
              ? element(split("/",k),1)
              : ""
        )
      )
      value_short = v
    }
    if (
      (
        length(split("/", k)) == 3 &&
        (startswith(k,"organizations/") || startswith(k,"folders/"))
      ) ||
      (
        length(split("/", k)) == 2 &&
        can(regex("^[0-9]+$", element(split("/",k),0)))
      )
    )
  }

  parent     = data.google_tags_tag_key.keys[each.value.parent_key].name
  short_name = each.value.value_short
}

# Direct bucket-level tag bindings
resource "google_tags_tag_binding" "bindings" {
  provider = google-beta
  for_each = toset(distinct([
    for _, v in data.google_tags_tag_value.values : v.name
  ]))

  parent    = "//storage.googleapis.com/projects/_/buckets/${google_storage_bucket.bucket.name}"
  tag_value = each.value
}