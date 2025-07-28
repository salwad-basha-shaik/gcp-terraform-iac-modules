variable "project_id" {
  description = "Project ID"
  type        = string
}

variable "monitoring_alert_policy_overrides" {
  description = "Override values for alert policies. Example: { gce-instance-stopped-alert = { duration = \"60s\", threshold = 10 } }"
  type = map(object({
    duration  = optional(string)
    threshold = optional(number)
  }))
  default = {}
}

variable "email_channel_id" {
  description = "List of notification channel IDs for Google Monitoring alerts."
  type        = list(string)
}