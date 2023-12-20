variable "service_account_id" {
  description = "The ID of the Google Cloud service account."
}

variable "roles" {
  description = "List of roles to assign to the service account."
  type        = list(string)
}

variable "members" {
  description = "List of members to bind to the roles."
  type        = list(string)
}
