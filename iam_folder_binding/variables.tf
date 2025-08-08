variable "folder_id" {
  description = "The GCP folder ID"
  type        = string
}

variable "bindings" {
  description = "IAM bindings in the format [{role = ..., members = [...]}, ...]"
  type = list(object({
    role    = string
    members = list(string)
  }))
}

variable "parent_type" {
  description = "Parent type for the project. Must be either 'organizations' or 'folders'."
  type        = string
  default     = "folders"
}