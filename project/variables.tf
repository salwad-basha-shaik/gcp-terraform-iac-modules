
module "common_validation" {
  source       = "../common/"  
  labels       = var.labels
  platform_name = var.platform_name
  environment   = var.environment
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

variable "project_id" {
  description = "Unique GCP Project ID. Must start with 'platform_name-', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters long."
  type        = string
  validation {
    condition = can(regex("^${var.platform_name}-[a-z0-9-]+-${var.environment}$", var.project_id)) && length(var.project_id) >= 6 && length(var.project_id) <= 30
    error_message = "Project ID must start with 'platform_name and ends with environment name', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters."
  }
}

variable "project_name" {
  description = "Human-readable project name. Must start with 'platform_name-usecase-environment', and only contain letters, numbers, spaces, and hyphens."
  type        = string
  validation {
    condition = can(regex("^${var.platform_name}-[a-z0-9-]+-${var.environment}$", var.project_id)) && length(var.project_id) >= 6 && length(var.project_id) <= 30
    error_message = "Project ID must start with 'platform_name and ends with environment name', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters."
  }
}

variable "parent_folder_id" {
  description = "Parent folder ID under which the project will be created."
  type        = string
  default     = null
}

variable "parent_type" {
  description = "Parent type for the project. Must be either 'organizations' or 'folders'."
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
  description = "Billing account ID to associate with the project. Must be a valid billing account ID."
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
    condition = alltrue([
      for key in local.mandatory_labels_keys : contains(keys(var.labels), key)
    ])
    error_message = "Labels must include all mandatory keys: ${join(", ", local.mandatory_labels_keys)}."
  }
}

variable "enable_services" {
  description = "List of Google Cloud APIs to enable for the project (e.g., ['compute.googleapis.com', 'storage.googleapis.com'])."
  type        = list(string)
  default     = []
}