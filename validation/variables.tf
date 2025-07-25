variable "labels" {
  description = "Labels to validate"
  type        = map(string)
}

variable "labels_yaml_path" {
  description = "Relative path to the common labels.yaml"
  type        = string
  default     = "../common/labels.yaml"
}

variable "project_name" {
  description = "Project name to validate"
  type        = string
  default     = ""
}

variable "required_project_prefix" {
  description = "Required prefix for project name"
  type        = string
  default     = "helix"
}

variable "bucket_name" {
  description = "Bucket name to validate"
  type        = string
  default     = ""
}

variable "required_bucket_prefix" {
  description = "Required prefix for bucket name"
  type        = string
  default     = "helix"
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

variable "project_id" {
  description = "Unique GCP Project ID. Must start with 'platform-', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters long."
  type        = string
  validation {
    condition = can(regex("^${var.platform}-[a-z0-9-]+-${var.environment}$", var.project_id)) && length(var.project_id) >= 6 && length(var.project_id) <= 30
    error_message = "Project ID must start with 'platform and ends with environment name', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters."
  }
}

variable "project_name" {
  description = "Human-readable project name. Must start with 'platform-usecase-environment', and only contain letters, numbers, spaces, and hyphens."
  type        = string
  validation {
    condition = can(regex("^${var.platform}-[a-z0-9-]+-${var.environment}$", var.project_name)) && length(var.project_name) >= 6 && length(var.project_name) <= 30
    error_message = "Project name must start with 'platform and ends with environment name', contain only lowercase letters, numbers, and hyphens, and be 6-30 characters."
  }
}