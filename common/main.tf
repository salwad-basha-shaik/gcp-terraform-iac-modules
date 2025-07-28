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
  description = "Name of the GCS bucket. Must start with 'helix' and contain only lowercase letters, numbers, and hyphens."
  type        = string
  default     = null
  validation {
    condition     = var.bucket_name == null || var.bucket_name == "" || can(regex("^helix[a-z0-9-]*$", var.bucket_name))
    error_message = "Bucket name must start with 'helix' and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "project_name" {
  description = "Name of the project. Must start with 'helix' and contain only lowercase letters, numbers, and hyphens."
  type        = string
  default     = null
  validation {
    condition     = var.project_name == null || var.project_name == "" || can(regex("^platform[a-z0-9-]*$", var.project_name))
    error_message = "Project name must start with 'helix' and contain only lowercase letters, numbers, and hyphens."
  }
}

variable "project_id" {
  description = "Project ID. Must start with 'helix' and contain only lowercase letters, numbers, and hyphens. Length must be 6-40 characters."
  type        = string
  default     = null
  validation {
    condition     = var.project_id == null || var.project_id == "" || (can(regex("^platform[a-z0-9-]*$", var.project_id)) && length(var.project_id) >= 6 && length(var.project_id) <= 40)
    error_message = "Project ID must start with 'helix', contain only lowercase letters, numbers, and hyphens, and be 6-40 characters."
  }
}