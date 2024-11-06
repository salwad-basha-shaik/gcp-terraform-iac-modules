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
variable "notification_email_address" {
  description = "List of email addresses for receiving notifications."
  type        = list(string)
}

# Optional variables for dynamic email lists
variable "team_emails" {
  description = "Dynamic team email addresses."
  type        = string
  default     = ""  # You can pass dynamic emails as a string
}

variable "email_list" {
  description = "Additional email addresses for notifications."
  type        = string
  default     = ""  # You can pass an additional email list as a string
}

variable "static_email" {
  description = "Static email addresses for notifications."
  type        = string
  default     = "HelixPlatformSystemsEngineering@equinix.com, Global-IT-CloudOps@equinix.com, abvarshney@equinix.com"
}
