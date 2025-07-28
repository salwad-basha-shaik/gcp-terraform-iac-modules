variable "project_id" {
  description = "The GCP project ID to deploy monitoring policies to."
  type        = string
}

variable "email_channel_id" {
  description = "The email channel ID for alert notifications."
  type        = string
}

variable "monitoring_alert_policy_overrides" {
  description = "List of monitoring alert policy overrides"
  type = list(object({
    name      = string
    duration  = string
    threshold = number
  }))
}