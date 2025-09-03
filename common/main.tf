locals {
  module-config  = yamldecode(file("../common/module-config.yaml"))
}

terraform {
  required_version = ">= 1.12.2"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.42, < 5.0"
    }
  }
}

variable "platform1" {
  description = "Name of the GCS bucket. Must contain only lowercase letters, numbers, and hyphens."
  type        = string
  default     = null
  validation {
    condition     = var.platform1 == null || var.platform1 == "" || can(regex("^[a-z0-9-]*$", var.platform1))
    error_message = "Bucket name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "platform" {
  description = "Name of the platform to which the project belongs. Used in project naming."
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.platform))
    error_message = "Platform name must contain only letters, numbers, and hyphens."
  }
}

variable "environment" {
  description = "Environment for the project (e.g., dev, sit, uat, prod). Used in project naming."
  type        = string
  validation {
    condition     = contains(["dev", "sit", "uat", "prod", "shared", "poc", "test"], var.environment)
    error_message = "Environment must be one of: dev, sit, uat, prod, shared, poc, test."
  }
}

variable "labels" {
  description = "Labels must only contain lowercase alphabets, numbers and hyphens. Must include all mandatory labels."
  type        = map(string)
  default     = {}
  validation {
    condition = alltrue([for key in local.module-config.mandatory_labels : contains(keys(var.labels), key)])
    error_message = "Labels must include all mandatory keys: ${join(", ", local.module-config.mandatory_labels)}."
  }

  validation {
    condition = alltrue([for k, v in var.labels : can(regex("^[a-z0-9-]+$", k)) && can(regex("^[a-z0-9-]+$", v))])
    error_message = "Label keys must only contain lowercase letters, numbers and hyphens (no '_' or '@')."
  }
}

variable "bucket_name" {
  description = "Name of the GCS bucket. Must contain only lowercase letters, numbers, hyphens, and underscores."
  type        = string
  default     = null
  validation {
    condition     = var.bucket_name == null || can(regex("^[a-z0-9_-]+$", var.bucket_name))
    error_message = "Bucket name must contain only lowercase letters, numbers, hyphens, and underscores."
  }
}

variable "storage_class" {
  description = "The storage class of the GCS bucket. Must be one of STANDARD, NEARLINE, COLDLINE, or ARCHIVE."
  type        = string
  default     = "STANDARD" # It's common to set a default for storage class

  validation {
    # The condition checks if the provided storage_class is one of the allowed values.
    # It converts the input to uppercase to make the check case-insensitive.
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], upper(var.storage_class))
    error_message = "ERROR: Storage class must be one of STANDARD, NEARLINE, COLDLINE, or ARCHIVE."
  }
}

# GCS access permission members validation

variable "access_permissions" {
  description = "List of access permissions for the GCS bucket. Each member must conform to specific formats."
  type = list(object({
    role    = string
    members = list(string)
  }))
  default = null
  nullable = true

  validation {
    condition = (
      var.access_permissions == null ||
      alltrue([
        for permission in var.access_permissions :
        alltrue([
          for member in permission.members :
          can(regex(
            "^((user|group):[a-zA-Z0-9._-]+@([a-zA-Z0-9-]+\\.)?equinix\\.com)$", member
          )) ||
          can(regex(
            "^serviceAccount:[a-zA-Z0-9._-]+@([a-zA-Z0-9-]+\\.)?iam\\.gserviceaccount\\.com$", member
          ))
        ])
      ])
    )
    error_message = <<EOT
Each member in 'access_permissions' must conform to specific formats:
- 'user:' or 'group:' members must end with '@equinix.com' (with optional subdomain like 'ap.' or 'eu.').
- 'serviceAccount:' members must end with '.iam.gserviceaccount.com'.
Example valid formats:
  - "user:someuser@equinix.com"
  - "user:someuser@ap.equinix.com"
  - "group:somegroup@eu.equinix.com"
  - "serviceAccount:my-sa@my-project.iam.gserviceaccount.com"
EOT
  }
}
