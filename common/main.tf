locals {
  module-config  = yamldecode(file("module-config.yaml"))
}

variable "platform_name" {
  description = "Name of the platform to which the project belongs. Used in project naming."
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.platform_name))
    error_message = "Platform name must contain only letters, numbers, and hyphens."
  }
}

variable "environment" {
  description = "Environment for the project (e.g., dev, sit, uat, prod). Used in project naming."
  type        = string
  validation {
    condition     = contains(["dev", "sit", "uat", "prod"], var.environment)
    error_message = "Environment must be one of: dev, sit, uat, prod."
  }
}

variable "labels" {
  description = "Key/value label pairs for the GCP project. Keys must not contain '_' or '@'; only hyphens, numbers, and strings allowed. Must include all mandatory labels."
  type        = map(string)
  default     = {}
  validation {
    condition = alltrue([
      for key in local.module-config.mandatory_labels : contains(keys(var.labels), key)
    ]) && alltrue([
      for k, v in var.labels : can(regex("^[a-zA-Z0-9-]+$", k)) && can(regex("^[a-zA-Z0-9- ]+$", v))
    ])
    error_message = "Labels must include all mandatory keys: ${join(", ", local.module-config.mandatory_labels)}. Label keys must only contain lowercase letters, numbers, and hyphens (no '_' or '@')."
  }
}
