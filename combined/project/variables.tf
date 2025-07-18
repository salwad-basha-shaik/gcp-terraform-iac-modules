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

variable "services_to_enable" {
  type = list(string)
  default = []
}
variable "svc_project_id" {
  description = "Id of the SVC project"
  type        = string
}



variable "type" {
  type        = string
  description = "(Required) The type of the notification channel. Valid values are `email`, `slack`, `sms`, `webhook_basicauth` and `pagerduty`."
}


variable "project" {
  type        = string
  description = "(Optional) The ID of the project in which the resource belongs. If it is not set, the provider project is used."
  default     = null
}

variable "notification_channel_display_name" {
  type        = string
  description = "(Optional) An optional human-readable name for this notification channel. It is recommended that you specify a non-empty and unique name in order to make it easier to identify the channels in your project, though this is not enforced. The display name is limited to 512 Unicode characters."
  default     = null
}

variable "notification_channel_description" {
  type        = string
  description = "(Optional) An optional human-readable description of this notification channel. This description may provide additional details, beyond the display name, for the channel. This may not exceed 1024 Unicode characters."
  default     = "Notification managed by the mineiros-io/terraform-google-monitoring-notification-channel Terraform module."
}

variable "enabled" {
  type        = bool
  description = "(Optional) Whether notifications are forwarded to the described channel. This makes it possible to disable delivery of notifications to a particular channel without removing the channel from all alerting policies that reference the channel. This is a more convenient approach when the change is temporary and you want to receive notifications from the same set of alerting policies on the channel at some point in the future."
  default     = true
}

variable "nc_labels" {
  type        = map(string)
  description = "(Optional) Configuration fields that define the channel and its behavior. Labels with sensitive data should be configured via the 'sensitive_labels' block."
  default     = {}
}

variable "user_labels" {
  type        = map(string)
  description = "(Optional) User-supplied key/value data that does not need to conform to the corresponding notification channel schema, unlike the `labels` field. The field can contain up to 64 entries. Each key and value is limited to 63 Unicode characters or 128 bytes, whichever is smaller. Labels and values can contain only lowercase letters, numerals, underscores, and dashes. Keys must begin with a letter."
  default     = {}
}

variable "sensitive_labels" {
  # type = object({
  #   # (Optional) An authorization token for a notification channel. Channel types that support this field include: `slack` Note: This property is sensitive and will not be displayed in the plan.
  #   auth_token = optional(string)
  #   # (Optional) An password for a notification channel. Channel types that support this field include: `webhook_basicauth` Note: This property is sensitive and will not be displayed in the plan.
  #   password = optional(string)
  #   # (Optional) An servicekey token for a notification channel. Channel types that support this field include: `pagerduty` Note: This property is sensitive and will not be displayed in the plan.
  #   service_key = optional(string)
  # })
  type        = any
  description = "(Optional) Different notification type behaviors are configured primarily using the the labels field on this resource. This block contains the labels which contain secrets or passwords so that they can be marked sensitive and hidden from plan output. The name of the field, eg: password, will be the key in the labels map in the api request. Credentials may not be specified in both locations and will cause an error. Changing from one location to a different credential configuration in the config will require an apply to update state."
  default     = null
}

variable "module_enabled" {
  type        = bool
  description = "(Optional) Whether to create resources within the module or not."
  default     = true
}

variable "module_timeouts" {
  description = "(Optional) How long certain operations (per resource type) are allowed to take before being considered to have failed."
  type        = any
  # type = object({
  #   google_monitoring_notification_channel = optional(object({
  #     create = optional(string)
  #     update = optional(string)
  #     delete = optional(string)
  #   }))
  # })
  default = {}
}

variable "module_depends_on" {
  type        = any
  description = "(Optional) A list of external resources the module depends on."
  default     = []
}

variable "metrics" {
  description = "A map of objects, where each object defines a Google Cloud Logging metric."
  type = map(object({
    name        = string
    project     = optional(string)
    filter      = string
    description = optional(string)
    metric_descriptor = optional(object({
      unit         = optional(string)
      value_type   = string # e.g., "INT64", "DOUBLE", "BOOL", "STRING", "DISTRIBUTION"
      metric_kind  = string # e.g., "GAUGE", "DELTA", "CUMULATIVE"
      display_name = optional(string)
      labels = optional(list(object({
        key         = string
        description = optional(string)
        value_type  = optional(string) # e.g., "STRING", "BOOL", "INT64"
      })), []) # Default to empty list if labels are not provided
    }))
  }))
  default = {} 
}

variable "policies" {
  type        = any
  description = "List of the actual alert configs"
}

variable "default_user_labels" {
  type        = map(any)
  description = "User labels to be set for __all__ alerts"
  default     = {}
}

variable "fallback_notification_channels" {
  type        = list(any)
  description = "List of 'display names' or 'id' for NCs to be set for all alerts that don't provide 'notificaiton_channels'"
  default     = []
}

variable "notification_channel_ids" {
  type        = map(string)
  description = "Enables you to provide the the NCs 'display name' instead of 'id', { nc_display_name: nc_id  } or output from tf-module-gcp-notification-channels"
  default     = {}
}


variable "policies" {
  type        = any
  description = "List of the actual alert configs"
}

variable "default_user_labels" {
  type        = map(any)
  description = "User labels to be set for __all__ alerts"
  default     = {}
}

variable "fallback_notification_channels" {
  type        = list(any)
  description = "List of 'display names' or 'id' for NCs to be set for all alerts that don't provide 'notificaiton_channels'"
  default     = []
}

variable "notification_channel_ids" {
  type        = map(string)
  description = "Enables you to provide the the NCs 'display name' instead of 'id', { nc_display_name: nc_id  } or output from tf-module-gcp-notification-channels"
  default     = {}
}
