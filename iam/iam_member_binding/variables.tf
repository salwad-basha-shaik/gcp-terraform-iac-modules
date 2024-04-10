variable "project_id" {
  description = "Project id"
  type        = string
  default     = ""
}

variable "org_id" {
  description = "Variable for organization ID"
  type        = string
  default     = ""
}

variable "iam_members" {
  description = "The list of IAM members to grant permissions on the bucket."
  type = list(object({
    role   = string
    member = string
  }))
}
