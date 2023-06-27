variable "folder_name" {
  description = "Name of the folder"
  type        = string
}

variable "parent_folder_id" {
  description = "ID of the parent folder"
  type        = string
}

variable "parent_type" {
  type        = string
  description = "Type of the parent resource. One of `organizations` or `folders`."
  default     = "folders"
}

variable "role_bindings" {
  description = "List of role bindings"
  type        = map(object({
    role_name = string
    members   = list(string)
  }))
  default = {}
}