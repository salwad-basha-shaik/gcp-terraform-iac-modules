variable "project_id" {
  description = "The GCP project ID where the service account will be created"
  type        = string
}

variable "account_id" {
  description = <<EOT
The account id that should be used to generate the service account email address (unique within project).
Format: SA-<APP_GROUP>-<APPNAME>-<USECASE>-<CALLER_SEQ>-<ENV>
Example: sa-hlx-appnam-usecas-cal01-env
No. of Characters: 2-3 - 6 - 6 - 5 - 4
EOT
  type        = string

  validation {
    condition     = can(regex("^sa-[a-z0-9]{2,3}-[a-z0-9]{6}-[a-z0-9]{6}-[a-z0-9]{5}-[a-z0-9]{4}$", lower(var.account_id)))
    error_message = "The account_id must match the format: sa-<app_group>-<appname>-<usecase>-<caller_seq>-<env> (e.g., sa-hlx-appnam-usecas-cal01-env) with No. of Characters: 2 - 3 - 6 - 6 - 5 - 4."
  }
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
