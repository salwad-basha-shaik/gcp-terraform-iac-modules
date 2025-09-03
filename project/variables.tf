
# module "common_validation" {
#   source       = "../common/"  
#   labels       = var.labels
#   platform = var.platform
#   environment   = var.environment
# }

variable "platform" {
  description = "Name of the platform to which the project belongs. Used in project naming."
  type        = string
#  validation {
#    condition     = can(regex("^[a-zA-Z0-9-]+$", var.platform))
#    error_message = "Platform name must contain only letters, numbers, and hyphens."
#  }
}

variable "environment" {
  description = "Environment for the project (e.g., dev, sit, uat, prod). Used in project naming."
  type        = string
#  validation {
#    condition     = contains(["dev", "sit", "uat", "prod", "poc", "test", "shared"], var.environment)
#    error_message = "Environment must be one of: dev, sit, uat, prod, poc, test, shared."
#  }
}

variable "project_id" {
  description = "Unique GCP Project ID. Must start with 'platform-', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters long."
  type        = string
#  validation {
#    condition = can(regex("^${var.platform}-[a-z0-9-]+-${var.environment}$", var.project_id)) && length(var.project_id) >= 6 && length(var.project_id) <= 30
#    error_message = "Project ID must start with 'platform and ends with environment name', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters."
#  }
}

variable "project_name" {
  description = "Human-readable project name. Must start with 'platform-usecase-environment', and only contain letters, numbers, spaces, and hyphens."
  type        = string
#  validation {
#    condition = can(regex("^${var.platform}-[a-z0-9-]+-${var.environment}$", var.project_name)) && length(var.project_name) >= 6 && length(var.project_name) <= 30
#    error_message = "Project name must start with 'platform and ends with environment name', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters."
#  }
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
  description = "Organization ID. Must be provided if parent_type is 'organizations'."
  type        = string
  default     = null
}

variable "billing_account" {
  description = "Billing account ID to associate with the project. Must be a valid billing account ID."
  type        = string
}

variable "labels" {
  description = "Label Key, Value pairs for the GCP project. Keys must not contain '_' or '@'; only hyphens, numbers, and strings allowed. Must include all mandatory labels."
  type        = map(string)
}

variable "api-services" {
  description = "List of Google Cloud APIs to enable for the project (e.g., ['compute.googleapis.com', 'storage.googleapis.com'])."
  type        = list(string)
  default     = []
}
