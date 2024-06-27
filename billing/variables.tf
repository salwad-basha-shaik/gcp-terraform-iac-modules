variable "project_id" {
  description = "The ID of the GCP project where the budget will be created."
  type        = string
}

variable "budget_amount" {
  description = "The amount set for the budget in USD."
  type        = number
}

variable "notification_emails" {
  description = "Email addresses to notify when the budget threshold is exceeded."
  type        = list(string)
}

variable "alert_threshold_percent" {
  description = "The percentage threshold to trigger alerts."
  type        = number
}

variable "filter_credit_types" {
  description = "Optional. Credit types to include in the budget calculation. Defaults to ['CREDIT']."
  type        = list(string)
  default     = ["CREDIT"]
}

variable "budget_display_name" {
  description = "Optional. Display name for the budget."
  type        = string
  default     = "Monthly Budget"
}

