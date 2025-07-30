variable "buckets" {
  description = "List of bucket objects, each with its own settings and IAM bindings."
  type = list(object({
    bucket_name               = string
    location                  = string
    storage_class             = string
    labels                    = map(string)
    uniform_bucket_level_access = optional(bool)
    force_destroy             = optional(bool)
    public_access_prevention  = string
    versioning                = bool
    retention_policy          = optional(object({
      is_locked        = bool
      retention_period = number
    }))
    encryption                = optional(object({
      default_kms_key_name = string
    }))
    website                   = optional(map(any))
    cors                      = optional(list(object({
      origin          = list(string)
      method          = list(string)
      response_header = list(string)
      max_age_seconds = number
    })))
    custom_placement_config   = optional(object({
      data_locations = list(string)
    }))
    lifecycle_rules           = optional(list(object({
      action    = object({
        type         = string
        storage_class = optional(string)
      })
      condition = object({
        age                        = optional(number)
        created_before             = optional(string)
        with_state                 = optional(string)
        matches_storage_class      = optional(string)
        matches_prefix             = optional(string)
        matches_suffix             = optional(string)
        num_newer_versions         = optional(number)
        custom_time_before         = optional(string)
        days_since_custom_time     = optional(number)
        days_since_noncurrent_time = optional(number)
        noncurrent_time_before     = optional(string)
      })
    })))
    log_bucket                 = optional(string)
    log_object_prefix          = optional(string)
    iam_bindings               = optional(list(object({
      role    = string
      members = list(string)
    })))
    environment                = optional(string)
    platform                   = optional(string)
  }))
}

variable "project_id" {
  description = "The ID of the project to create the bucket in."
  type        = string
}

variable "environment" {
  description = "The environment in which the resource is deployed."
  type        = string
}

variable "platform" {
  description = "Name of the platform to which the project belongs. Used in project naming."
  type        = string
}

variable "labels" {
  description = "Labels"
  type        = map(string)
}