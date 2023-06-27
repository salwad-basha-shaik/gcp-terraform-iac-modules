variable "parent_folder_id" {
  description = "ID of the parent folder"
  type        = string
}

variable "project_id" {
  description = "ID of the project"
  type        = string
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "parent_type" {
  type        = string
  description = "Type of the parent resource. One of `organizations` or `folders`."
  default     = "folders"
}

variable "environment" {
  description = "Environment of the project"
  type        = string
}

variable "purpose" {
  description = "Purpose of the project"
  type        = string
}

variable "role_bindings" {
  description = "List of role bindings"
  type        = map(object({
    role_name = string
    members   = list(string)
  }))
  default = {}
}