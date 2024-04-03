variable "org_id  " {
  description = "Org id"
  type        = string
}

variable "iam_members" {
  description = "The list of IAM members to grant permissions on the Org."
  type = list(object({
    role   = string
    member = string
  }))
}
