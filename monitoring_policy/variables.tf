variable "project_id" {
  description = "The project id"
  type        = string
}

variable "monitoring_alert_policies" {
  description = "Map of alert policies to create"
  type = map(object({
    display_name          = string
    combiner              = string
    enabled               = bool
    documentation         = string
    notification_channels = list(string)
    conditions = list(object({
      display_name    = string
      name            = optional(string)
      comparison      = string
      duration        = string
      filter_template = optional(string)
      filter          = optional(string)
      threshold_value = optional(number)
      threshold       = optional(number)
      aggregations    = optional(list(any), [])
      trigger         = optional(list(any), [])
    }))
  }))
}

variable "labels" {
  description = "Labels to apply"
  type        = map(string)
}

variable "mandatory_labels_keys" {
  description = "Mandatory label keys"
  type        = list(string)
}