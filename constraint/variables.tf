variable "parent" {
  description = "Organization ID, e.g. organizations/123456789"
  type        = string
}

variable "constraint_name" {
  description = "Constraint name, e.g. custom.requireLabels"
  type        = string
}

variable "display_name" {
  description = "Display name for the constraint"
  type        = string
}

variable "description" {
  description = "Description for the constraint"
  type        = string
}

variable "resource_types" {
  type        = list(string)
  description = "List of GCP resource types the constraint applies to"
}

variable "method_types" {
  description = "List of method types to enforce"
  type        = list(string)
}

variable "condition" {
  description = "CEL condition for the constraint"
  type        = string
}

variable "action_type" {
  description = "Action type, e.g. DENY"
  type        = string
}
