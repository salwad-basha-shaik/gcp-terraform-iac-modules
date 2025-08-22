variable "role_id" {
  type        = string
  description = "ID of the Custom Role."
}

variable "role_name" {
  type        = string
  description = "Human-readable name of the Custom Role, defaults to role_id."
  default     = ""
}

variable "roles" {
  type        = list(string)
  description = "List of base predefined roles to use to compose custom role."
  default     = []
}

variable "permissions" {
  type        = list(string)
  description = "IAM permissions assigned to Custom Role."
  default     = []
}

variable "excluded_permissions" {
  type        = list(string)
  description = "List of permissions to exclude from custom role."
  default     = []
}

variable "description" {
  type        = string
  description = "Description of Custom role."
  default     = ""
}

variable "stages" {
  type        = string
  description = "The current launch stage of the role. Defaults to GA."
  default     = "GA"
}

variable "parent_id" {
  type        = string
  description = "Variable for project or organization ID."
}

variable "parent_type" {
  type        = string
  description = "String variable to denote if custom role is at project or organization level."
  default     = "project"

  validation {
    condition     = contains(["org", "project"], var.parent_type)
    error_message = "Invalid parent_type. Must be either 'org' or 'project'."
  }
}

