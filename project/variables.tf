variable "project_id" {
  description = "Unique GCP Project ID. Must start with 'platform_name-', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters long."
  type        = string
  validation {
    condition     = can(regex("^platform_name-[a-z]([-a-z0-9]{4,28}[a-z0-9])?$", var.project_id))
    error_message = "Project ID must start with 'platform_name-', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters."
  }
}

variable "project_name" {
  description = "Human-readable project name. Must start with 'platform_name-usecase-environment', and only contain letters, numbers, spaces, and hyphens."
  type        = string
  validation {
    condition     = can(regex("^platform_name-usecase-environment-[a-zA-Z0-9- ]+$", var.project_name))
    error_message = "Project name must start with 'platform_name-usecase-environment-' and only contain letters, numbers, spaces, and hyphens."
  }
}

variable "parent_folder_id" {
  description = "Parent folder ID under which the project will be created. Pulled from config."
  type        = string
  default     = null
}

variable "parent_type" {
  description = "Parent type for the project. Must be either 'organizations' or 'folders'. Pulled from config."
  type        = string
  validation {
    condition     = var.parent_type == "organizations" || var.parent_type == "folders"
    error_message = "Parent type must be either 'organizations' or 'folders'."
  }
}

variable "org_id" {
  description = "Organization ID. Pulled from config."
  type        = string
  default     = null
}

variable "billing_account" {
  description = "Billing account ID to associate with the project. Pulled from config."
  type        = string
}

locals {
  all_labels_from_yaml  = yamldecode(file("../common/labels.yaml"))
  mandatory_labels_keys = local.all_labels_from_yaml.mandatory_labels_keys
}

variable "labels" {
  description = "Key/value label pairs for the GCP project. Keys must not contain '_' or '@'; only hyphens, numbers, and strings allowed. Must include all mandatory labels."
  type        = map(string)
  default     = {}

  validation {
    condition = (
      length(var.labels) == 0 && length(local.mandatory_labels_keys) > 0 ? false :
      alltrue([for label_key in local.mandatory_labels_keys : contains(keys(var.labels), label_key)]) &&
      alltrue([for k, v in var.labels : can(regex("^[a-zA-Z0-9-]+$", k)) && !contains(k, "_") && !contains(k, "@")])
    )
    error_message = "Labels must include all mandatory keys (${join(", ", local.mandatory_labels_keys)}), and label keys must only contain letters, numbers, and hyphens (no '_' or '@')."
  }
}

variable "enable_services" {
  description = "List of Google Cloud APIs to enable for the project (e.g., ['compute.googleapis.com', 'storage.googleapis.com'])."
  type        = list(string)
  default     = []
}