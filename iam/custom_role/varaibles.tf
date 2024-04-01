variable "project_id" {
  description = "The ID of the project where the custom IAM role will be created."
  type        = string
}

variable "custom_role_id" {
  description = "The ID of the custom IAM role."
  type        = string
}

variable "custom_role_title" {
  description = "The title of the custom IAM role."
  type        = string
}

variable "custom_role_description" {
  description = "The description of the custom IAM role."
  type        = string
}

variable "custom_role_permissions" {
  description = "The list of permissions to be associated with the custom IAM role."
  type        = list(string)
}

variable "target_id" {
  type        = string
  description = "Variable for project or organization ID."
}

variable "target_level" {
  type        = string
  description = "String variable to denote if custom role being created is at project or organization level."
  default     = "project"
}
