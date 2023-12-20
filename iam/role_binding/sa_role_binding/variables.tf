# variables.tf

variable "iam_bindings" {
  description = "List of IAM bindings to create."
  type        = list(object({
    service_account_id = string
    role               = string
    members            = list(string)
  }))
}
