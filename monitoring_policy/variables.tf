variable "project_id" {
  description = "Project ID"
  type        = string
}

variable "monitoring_alert_policy" {
  description = "List of monitoring alert policy objects"
  type        = list(object({
    name = string
  }))
}

variable "email_channel_id" {
  description = "List of notification channel IDs for Google Monitoring alerts."
  type        = list(string)
}