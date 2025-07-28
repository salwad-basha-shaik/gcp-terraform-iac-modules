variable "monitoring_alert_policy" {
  description = "List of monitoring alert policy overrides"
  type = list(object({
    name      = string
    duration  = string
    threshold = number
  }))
}

variable "project_id" {
  description = "Project ID"
  type        = string
}

variable "email_channel_id" {
  description = "Notification channel ID"
  type        = string
}

variable "monitoring_alert_policy" {
  description = "List of monitoring alert policy overrides"
  type = list(object({
    name      = string
    duration  = string
    threshold = number
  }))
}