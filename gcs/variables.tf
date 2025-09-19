variable "bucket_name" {
  type        = string
  description = "The name of the GCS bucket"
}

variable "environment" {
  description = "The environment in which the resource is deployed."
  type        = string
}

variable "platform" {
  description = "Name of the platform to which the project belongs. Used in project naming."
  type        = string
}

variable "project_id" {
  description = "The ID of the project to create the bucket in."
  type        = string
}

variable "location" {
  description = "The location of the bucket."
  type        = string
}

variable "storage_class" {
  description = "The Storage Class of the new bucket."
  type        = string
  default     = "STANDARD"
}

variable "labels" {
  description = "Labels"
  type        = map(string)
}

variable "bucket_policy_only" {
  description = "Enables Bucket Policy Only access to a bucket."
  type        = bool
  default     = true
}

variable "versioning" {
  description = "While set to true, versioning is fully enabled for this bucket."
  type        = bool
  default     = false
}

variable "force_destroy" {
  description = "When deleting a bucket, this boolean option will delete all contained objects. If false, Terraform will fail to delete buckets which contain objects."
  type        = bool
  default     = false
}


variable "access_permissions" {
  description = "List of access permissions for the GCS bucket. Each element is a map with a role and a list of members."
  type = list(object({
    role    = string
    members = list(string)
  }))
  default = null
  nullable = true
}


variable "retention_policy" {
  description = "Configuration of the bucket's data retention policy for how long objects in the bucket should be retained."
  type = object({
    is_locked        = bool
    retention_period = number
  })
  default = null
}

variable "custom_placement_config" {
  description = "Configuration of the bucket's custom location in a dual-region bucket setup. If the bucket is designated a single or multi-region,the variable are null."
  type = object({
    data_locations = list(string)
  })
  default = null
}

variable "cors" {
  description = "Configuration of CORS for bucket with structure as defined in https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket#cors."
  type        = any
  default     = []
}

variable "encryption" {
  description = "A Cloud KMS key that will be used to encrypt objects inserted into this bucket"
  type = object({
    default_kms_key_name = string
  })
  default = null
}


variable "lifecycle_rules" {
  description = "Lifecycle rules. Need at least one valid condition. SetStorageClass requires storage_class. with_state (if set) must be LIVE or ARCHIVED."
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
      for r in var.lifecycle_rules : (
        (
          # Any positive numeric condition
          try(r.condition.age, 0) > 0 ||
          try(r.condition.num_newer_versions, 0) > 0 ||
          try(r.condition.days_since_custom_time, 0) > 0 ||
          try(r.condition.days_since_noncurrent_time, 0) > 0
        ) ||
        (
          # Any non-empty string condition
          try(length(trimspace(r.condition.created_before)) > 0, false) ||
          try(length(trimspace(r.condition.custom_time_before)) > 0, false) ||
          try(length(trimspace(r.condition.noncurrent_time_before)) > 0, false) ||
          try(length(trimspace(r.condition.with_state)) > 0, false) ||
          try(length(trimspace(r.condition.matches_storage_class)) > 0, false) ||
          try(length(trimspace(r.condition.matches_prefix)) > 0, false) ||
          try(length(trimspace(r.condition.matches_suffix)) > 0, false)
        )
      )
      &&
      # SetStorageClass must have storage_class
      (r.action.type != "SetStorageClass" || try(length(trimspace(r.action.storage_class)) > 0, false))
      &&
      # with_state if present must be LIVE/ARCHIVED
      (!can(r.condition.with_state) || !try(length(r.condition.with_state) > 0, false) || contains(["LIVE","ARCHIVED"], upper(trimspace(r.condition.with_state))))
    ])
    error_message = "Each lifecycle rule needs at least one valid condition; SetStorageClass requires storage_class; with_state must be LIVE or ARCHIVED."
  }
}


variable "log_bucket" {
  description = "The bucket that will receive log objects."
  type        = string
  default     = null
}

variable "log_object_prefix" {
  description = "The object prefix for log objects. If it's not provided, by default GCS sets this to this bucket's name"
  type        = string
  default     = null
}

variable "website" {
  type        = map(any)
  default     = {}
  description = "Map of website values. Supported attributes: main_page_suffix, not_found_page"
}

variable "public_access_prevention" {
  description = "Prevents public access to a bucket. Acceptable values are inherited or enforced. If inherited, the bucket uses public access prevention, only if the bucket is subject to the public access prevention organization policy constraint."
  type        = string
  default     = "enforced"
}