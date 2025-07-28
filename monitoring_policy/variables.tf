variable "project_id" {
  description = "Project ID"
  type        = string
}

variable "email_channel_id" {
  description = "List of notification channel IDs for Google Monitoring alerts."
  type        = list(string)
}

variable "monitoring_alert_policies" {
  description = "List of monitoring alert policies, each can have override"
  type = list(object({
    name     = string
    override = optional(object({
      duration  = optional(string)
      threshold = optional(number)
    }))
  }))
}