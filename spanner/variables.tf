variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "instance_name" {
  description = "The name of the Spanner instance"
  type        = string
}

variable "config" {
  description = "The config of the Spanner instance (e.g., regional-us-central1)"
  type        = string
}

variable "display_name" {
  description = "The display name of the Spanner instance"
  type        = string
}

variable "num_nodes" {
  description = "The number of nodes allocated to this instance"
  type        = number
  default     = null
}

variable "processing_units" {
  description = "The number of processing units allocated to this instance"
  type        = number
  default     = null
}

variable "edition" {
  description = "The edition of the Spanner instance. Options: STANDARD, ENTERPRISE, ENTERPRISE_PLUS"
  type        = string
  default     = "STANDARD"
  
  validation {
    condition     = contains(["STANDARD", "ENTERPRISE", "ENTERPRISE_PLUS"], var.edition)
    error_message = "Edition must be one of: STANDARD, ENTERPRISE, ENTERPRISE_PLUS."
  }
}

variable "labels" {
  description = "Labels to apply to the Spanner instance"
  type        = map(string)
  default     = {}
}

variable "autoscaling_config" {
  description = "Autoscaling configuration for the Spanner instance"
  type = object({
    max_nodes                                 = optional(number, null)
    max_processing_units                      = optional(number, null)
    min_nodes                                 = optional(number, null)
    min_processing_units                      = optional(number, null)
    high_priority_cpu_utilization_percent    = optional(number, 65)
    storage_utilization_percent              = optional(number, 95)
  })
  default = null

  validation {
    condition = var.autoscaling_config == null || (
      # Must not mix node-based and processing-unit-based autoscaling limits
      !(
        (
          (try(var.autoscaling_config.min_nodes, null) != null || try(var.autoscaling_config.max_nodes, null) != null)
          &&
          (try(var.autoscaling_config.min_processing_units, null) != null || try(var.autoscaling_config.max_processing_units, null) != null)
        )
      ) &&
      # Must provide at least one pair (either nodes or processing units)
      (
        (
          try(var.autoscaling_config.min_nodes, null) != null || try(var.autoscaling_config.max_nodes, null) != null ||
          try(var.autoscaling_config.min_processing_units, null) != null || try(var.autoscaling_config.max_processing_units, null) != null
        )
      )
    )
    error_message = "autoscaling_config: specify either node-based (min/max_nodes) OR processing unit-based (min/max_processing_units) values, not both. Provide at least one pair.";
  }
}

variable "force_destroy" {
  description = "When deleting a spanner instance, this boolean option will delete all backups of this instance"
  type        = bool
  default     = false
}

variable "databases" {
  description = "List of databases to create in the Spanner instance"
  type = list(object({
    name                     = string
    version_retention_period = optional(string, "1h")
    deletion_protection      = optional(bool, true)
    enable_drop_protection   = optional(bool, false)
    database_dialect         = optional(string, "GOOGLE_STANDARD_SQL")
    encryption_config = optional(object({
      kms_key_name = string
    }), null)
    iam_bindings = optional(list(object({
      role    = string
      members = list(string)
      condition = optional(object({
        title       = string
        description = optional(string)
        expression  = string
      }), null)
    })), [])
    roles = optional(list(object({
      name   = string
      grants = optional(list(string), [])
    })), [])
  }))
  default = []
}

variable "instance_iam_bindings" {
  description = "IAM bindings for the Spanner instance"
  type = list(object({
    role    = string
    members = list(string)
    condition = optional(object({
      title       = string
      description = optional(string)
      expression  = string
    }), null)
  }))
  default = []
}

variable "timeout_create" {
  description = "Timeout for creating resources"
  type        = string
  default     = "20m"
}

variable "timeout_update" {
  description = "Timeout for updating resources"
  type        = string
  default     = "20m"
}

variable "timeout_delete" {
  description = "Timeout for deleting resources"
  type        = string
  default     = "20m"
}