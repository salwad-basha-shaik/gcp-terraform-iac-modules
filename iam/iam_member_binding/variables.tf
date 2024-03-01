variable "project_id" {
  description = "Project id"
  type        = string
}

variable "iam_members" {
  description = "The list of IAM members to grant permissions on the bucket."
  type = list(object({
    role   = string
    member = string
  }))
}
