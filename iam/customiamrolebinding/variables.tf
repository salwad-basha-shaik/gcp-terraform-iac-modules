variable "custom_role" {
  description = "Name of the custom IAM role"
}

variable "members" {
  description = "List of IAM members to bind to the custom role"
  type        = list(string)
}

variable "project_id" {
  description = "Google Cloud project ID"
}