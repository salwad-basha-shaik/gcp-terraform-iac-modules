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
    condition     = contains(["dev", "sit", "uat", "prod"], var.environment)
    error_message = "Environment must be one of: dev, sit, uat, prod."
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
    error_message = "Storage class must be one of STANDARD, NEARLINE, COLDLINE, or ARCHIVE (case-insensitive)."
  }
}