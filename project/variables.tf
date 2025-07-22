variable "parent_folder_id" {
  description = "ID of the parent folder"
  type        = string
  default     = null
}

variable "project_id" {
  description = "ID of the project"
  type        = string
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "parent_type" {
  type        = string
  description = "Type of the parent resource. One of `organizations` or `folders`."
  default     = null
}

variable "environment" {
  description = "The environment in which the resource is deployed."
  type        = string
  validation {
    condition     = length(var.environment) <= 4
    error_message = "The environment must be a string with a maximum length of 4 characters.."
  }
}

variable "platform" {
  description = "The platform of the application"
  type        = string

  validation {
    condition     = length(var.platform) >= 2 && length(var.platform) <= 15
    error_message = "Platform must be between 2 and 15 characters long."
  }
}


# Define locals directly in this variables.tf file (alongside variable blocks)
locals {
  # NOTE: The path '../common/labels.yaml' is relative to THIS module's directory.
  # This path is still fragile if your directory structure changes.
  all_labels_from_yaml  = yamldecode(file("../common/labels.yaml"))
  mandatory_labels_keys = local.all_labels_from_yaml.mandatory_labels_keys
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the GCP project."
  type        = map(string)
  default     = {}

  validation {
    condition     = length(var.labels) == 0 && length(local.mandatory_labels_keys) > 0 ? false : alltrue([for label_key in local.mandatory_labels_keys : contains(keys(var.labels), label_key)])
    error_message = "Labels for the project must include all of the following: ${join(", ", local.mandatory_labels_keys)}. Please ensure all mandatory labels are provided."
  }
}

variable "use_organization" {
  description = "Set to true if the project is organized at the organization level, false if in a folder."
  type        = bool
  default     = false
}

variable "org_id" {
  description = "ID of the Organization"
  type        = string
  default     = null
}

variable "billing_account" {
  description = "The ID of the billing account to associate this project with"
  type        = string
}

variable "enable_services" {
  description = "A list of Google Cloud APIs to enable for the project (e.g., ['compute.googleapis.com', 'storage.googleapis.com'])"
  type        = list(string)
  default     = [] # Default to an empty list, so no APIs are enabled if not specified
}


# Monitoring Alert Policies
variable "monitoring_alert_policies" {
  description = "Map of monitoring alert policy configurations to create for the project."
  type = map(object({
    display_name          = string
    combiner              = string # "OR", "AND", "AND_WITH_NULL_VALUED_RESULTS"
    conditions            = list(object({
      display_name        = string
      filter_template     = string # This will contain a placeholder for project_id (e.g., "{{PROJECT_ID}}")
      duration            = string # e.g., "60s", "300s"
      comparison          = string # e.g., "COMPARISON_GT" (greater than), "COMPARISON_LT" (less than)
      threshold           = number
      aggregations        = optional(list(object({
        alignment_period   = string # e.g., "60s"
        per_series_aligner = string # e.g., "ALIGN_RATE", "ALIGN_MEAN"
        group_by_fields    = optional(list(string), []) # e.g., ["resource.instance_id"]
      })), [])
      trigger             = optional(list(object({
        count             = optional(number)
        percent           = optional(number)
      })), [])
    }))
    notification_channels = optional(list(string), []) # List of Monitoring Notification Channel IDs
    documentation         = optional(list(object({
      content             = string
      mime_type           = optional(string, "text/markdown")
    })), [])
    enabled               = optional(bool, true)
  }))
  default = {} # Default to an empty map
}

variable "email_notification_recipient" {
  description = "A list of email addresses to receive notifications for alerts."
  type        = list(string)
  default     = [] # Set a default empty list if no recipients are needed by default
}

variable "email_notification_display_name" {
  description = "The display name for the email notification channels."
  type        = string
  default     = "Terraform Managed Alerts"
}

variable "mandatory_labels_keys" {
  description = "A list of label keys that are mandatory for this resource, passed from the parent module."
  type        = list(string)
  default     = [] # Provide a default to make it optional if not always passed
}

variable "monitoring_alert_policies" {
  description = "A list of monitoring alert policy names to include."
  type        = list(string)
  default     = []
}