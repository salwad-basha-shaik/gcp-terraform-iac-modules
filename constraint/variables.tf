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

variable "resource_type" {
  description = "GCP resource type, e.g. storage.googleapis.com/Bucket"
  type        = string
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
