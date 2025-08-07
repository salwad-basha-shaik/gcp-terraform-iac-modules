variable "folder_name" {
  description = "Folder Name"
  type        = string
}

variable "parent_folder_id" {
  description = "Parent folder ID under which the project will be created."
  type        = string
  default     = null
}

variable "parent_type" {
  description = "Parent type for the project. Must be either 'organizations' or 'folders'."
  type        = string
  validation {
    condition     = var.parent_type == "organizations" || var.parent_type == "folders"
    error_message = "Parent type must be either 'organizations' or 'folders'."
  }
}