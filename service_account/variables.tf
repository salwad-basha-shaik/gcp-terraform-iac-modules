variable "project_id" {
  description = "The GCP project ID where the service account will be created"
  type        = string
}


#locals {
#  all_labels_from_yaml  = yamldecode(file("../common/conditions.yaml"))
#  pattern = local.all_labels_from_yaml.service_account_id_pattern
#}

locals {
  account_id_pattern = "^sa-[a-z0-9]{1,3}-[a-z0-9]{1,6}-[a-z0-9]{1,6}-[a-z0-9]{1,4}-[a-z0-9]{1,4}$"
}

variable "account_id_pattern" {
  type    = string
  default = "^sa-[a-z0-9]{1,3}-[a-z0-9]{1,6}-[a-z0-9]{1,6}-[a-z0-9]{1,4}-[a-z0-9]{1,4}$"
}

variable "account_id" {
  type = string
  validation {
    condition     = can(regex(var.account_id_pattern, lower(var.account_id)))
    error_message = "Invalid account_id format"
  }
}

# variable "account_id" {
#   description = <<EOT
# The account id that should be used to generate the service account email address (unique within project).
# Format: SA-<APP_GROUP>-<APPNAME>-<USECASE>-<CALLER_SEQ>-<ENV>
# Example: sa-hlx-app-use-c1-env
# No. of Characters (max): 2 - 3 - 6 - 6 - 4 - 4
# Each segment can be less than or equal to its max length.
# EOT
#   type        = string
#
#   validation {
#     condition     = can(local.pattern, lower(var.account_id)))
#     error_message = "The account_id must match the format: sa-<app_group>-<appname>-<usecase>-<caller_seq>-<env> (e.g., sa-hlx-app-use-c1-env) with each segment having up to its max allowed characters. No. of Char (max): 2 - 3 - 6 - 6 - 4 - 4"
#   }
# }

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
