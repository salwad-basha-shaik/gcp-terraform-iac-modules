variable "project_id" {
  description = "The GCP project ID where the service account will be created"
  type        = string
}

variable "account_id" {
  description = <<EOT
The account id that should be used to generate the service account email address (unique within project).
Format: SA-<PLATFORM>-<APPNAME>-<USECASE>-<CALLER>  No of letter limit - 3-3-9-7-5  
Example: sa-hlx-app-use-c1-env
No. of Characters (max): 3 - 3 - 9 - 7 - 5
Each segment can be less than or equal to its max length.
EOT
  type        = string

  validation {
    condition     = can(regex("^sa-[a-z0-9]{1,3}-[a-z0-9]{1,6}-[a-z0-9]{1,6}-[a-z0-9]{1,4}-[a-z0-9]{1,4}$", lower(var.account_id)))
    error_message = "The account_id must match the format: sa-<app_group>-<appname>-<usecase>-<caller_seq>-<env> (e.g., sa-hlx-app-use-c1-env) with each segment having up to its max allowed characters. No. of Char (max): 2 - 3 - 6 - 6 - 4 - 4"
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
