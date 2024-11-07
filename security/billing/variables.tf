variable "billing_account_id" {
  description = "The ID of the Google Cloud billing account."
  type        = string
}

variable "project_id" {
  description = "The ID of the Google Cloud project."
  type        = string
}

variable "budget_display_name" {
  description = "Display name for the billing budget."
  type        = string
}

variable "budget_amount" {
  description = "The amount set for the budget in USD."
  type        = number
}

variable "alert_threshold_percent" {
  description = "The percentage threshold to trigger alerts."
  type        = number
  default     = 80.0
}

variable "notification_channel_display_name" {
  description = "Display name for the notification channel."
  type        = string
}

variable "notification_channel_type" {
  description = "Type of notification channel (e.g., email)."
  type        = string
  default     = "email"
}

# Updated to handle multiple emails
variable "notification_email_addresses" {
  type = list(string)
  description = "List of email addresses for monitoring notification."
  default     = ["helixplatformsystemsengineering@equinix.com", "global-it-cloudops@equinix.com", "abvarshney@equinix.com"]
}

