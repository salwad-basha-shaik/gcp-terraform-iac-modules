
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

variable "org_id" {
  description = "Variable for organization ID"
  type        = string
  default     = ""
}

variable "project_id" {
  description = "Variable for Project ID"
  type        = string
  default     = ""
}
