variable "policy_scope" {
  description = "Scope at which to enforce the policy: organizations, folders, or projects"
  type        = string

  validation {
    condition     = contains(["projects", "organizations", "folders"], var.policy_scope)
    error_message = "policy_scope must be one of: projects, organizations, folders"
  }
}

variable "scope_id" {
  description = "ID of the scope (organization, folder, or project) based on policy_scope"
  type        = string
  default     = null
}

variable "constraint" {
  description = "Constraint to enforce, e.g., constraints/compute.requireOsLogin"
  type        = string
}

variable "allowed_values" {
  description = "List of allowed values"
  type        = list(string)
  default     = []
}

variable "denied_values" {
  description = "List of denied values"
  type        = list(string)
  default     = []
}

variable "enforce" {
  description = "Set to true to enforce the constraint"
  type        = bool
  default     = null
}

variable "allow_all" {
  description = "Set to true to allow all"
  type        = bool
  default     = null
}

variable "deny_all" {
  description = "Set to true to deny all"
  type        = bool
  default     = null
}

variable "inherit_from_parent" {
  description = "Whether to inherit policy from the parent"
  type        = bool
  default     = false
}

variable "reset" {
  description = "Whether to reset the policy"
  type        = bool
  default     = false
}
