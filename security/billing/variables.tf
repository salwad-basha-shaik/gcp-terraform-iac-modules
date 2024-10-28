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
  default     = "Haas Project Billing Budget"
}

variable "budget_amount" {
  description = "The amount set for the budget in USD."
  type        = number
  default     = 100.0
}

variable "alert_threshold_percent" {
  description = "The percentage threshold to trigger alerts."
  type        = number
  default     = 80.0
}

variable "notification_channel_display_name" {
  description = "Display name for the notification channel."
  type        = string
  default     = "Haas project Notification Channel"
}

variable "notification_channel_type" {
  description = "Type of notification channel (e.g., email)."
  type        = string
  default     = "email"
}

variable "notification_email_address" {
  description = "Email address for receiving notifications."
  type        = string
}
