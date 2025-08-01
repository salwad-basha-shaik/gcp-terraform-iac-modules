variable "policy_scope" {
  description = "Scope at which to enforce the policy: organization, folder, or project"
  type        = string
}

variable "org_id" {
  description = "Organization ID (if policy_scope is organization)"
  type        = string
  default     = null
}

variable "folder_id" {
  description = "Folder ID (if policy_scope is folder)"
  type        = string
  default     = null
}

variable "project_id" {
  description = "Project ID (if policy_scope is project)"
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

variable "etag" {
  description = "Tag for policy changes"
  type        = string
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
