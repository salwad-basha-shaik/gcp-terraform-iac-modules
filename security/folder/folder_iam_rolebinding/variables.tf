variable "folders" {
  description = "Folders to add the IAM policies/bindings"
  type        = string
}

variable "iam_members" {
  description = "The list of IAM members to grant permissions on the folder."
  type = list(object({
    role   = string
    member = string
  }))
  default = []
}

