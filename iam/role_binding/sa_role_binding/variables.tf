# variables.tf

variable "service_account_id" {
  description = "The ID of the Google Cloud service account."
}

variable "iam_bindings" {
  description = "List of IAM bindings to create."
  type        = list(object({
    role    = string
    members = list(string)
  }))
}
