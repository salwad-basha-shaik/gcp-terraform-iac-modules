variable "service_account_id" {
  description = "ID of the service account."
}

variable "roles" {
  description = "List of IAM roles to be assigned."
  type        = list(string)
}

variable "members" {
  description = "List of IAM members to be assigned to the roles."
  type        = list(string)
}
