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

variable "application_name" {
  description = "The name of the application"
  type        = string

  validation {
    condition     = length(var.application_name) <= 15
    error_message = "Application name must be 15 characters or fewer."
  }
}
variable "role_bindings" {
  description = "List of role bindings"
  type        = map(object({
    role_name = string
    members   = list(string)
  }))
  default = {}
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the project."
  type        = map(string)
  default     = null
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date'and 'software-version' ."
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
      filter              = string # Monitoring filter, e.g., "metric.type=\"compute.googleapis.com/instance/cpu/utilization\" resource.type=\"gce_instance\""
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

# Notification Channel ID (example - you'll provide its value)
variable "email_notification_channel_id" {
  description = "The ID of a pre-existing email notification channel for alerts. E.g., projects/YOUR_PROJECT_ID/notificationChannels/123456789"
  type        = string
  # No default here, as it should be provided by the user if policies use it.
}