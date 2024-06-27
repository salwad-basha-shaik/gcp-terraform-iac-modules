variable "project" {
  description = "Project to add the IAM policies/bindings"
  type        = string
}

variable "iam_members" {
  description = "The list of IAM members to grant permissions on the BQ Datasets."
  type = list(object({
    role   = string
    member = string
  }))
  default = []
}

variable "dataset_ids" {
  description = "Unique ID for the dataset being provisioned."
  type        = list(string)
}

variable "role" {
  description = "Role type, either 'read' for viewer or 'write' for editor"
  type        = string
}
