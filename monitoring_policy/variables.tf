variable "project_id" {
  description = "Project ID"
  type        = string
}

variable "email_channel_id" {
  description = "List of notification channel IDs for Google Monitoring alerts."
  type        = list(string)
}

variable "monitoring_alert_policy" {
  description = "List of alert policy names for monitoring module"
  type        = list(object({
    name = string
  }))
}

variable "monitoring_alert_policy_overrides" {
  description = "Optional overrides for alert policies (duration, threshold etc)"
  type = map(object({
    duration  = optional(string)
    threshold = optional(number)
  }))
  default = {}
}