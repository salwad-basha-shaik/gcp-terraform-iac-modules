variable "project_id" {
  description = "The GCP project ID where the service account will be created"
  type        = string
}

variable "account_id" {
  description = "The account id that should be used to generate the service account email address (unique within project)"
  type        = string
}

variable "display_name" {
  description = "The display name for the service account"
  type        = string
  default     = ""
}

variable "description" {
  description = "The description for the service account"
  type        = string
  default     = ""
}

variable "disabled" {
  description = "Whether to disable the service account. Defaults to false (enabled)"
  type        = bool
  default     = false
}
