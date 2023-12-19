# main.tf

variable "account_id" {
  description = "The ID for the Google Cloud service account."
}

variable "display_name" {
  description = "The display name for the Google Cloud service account."
}

variable "roles" {
  description = "List of roles to assign to the service account."
  type        = list(string)
}

variable "members" {
  description = "List of members to bind to the roles."
  type        = list(string)
}

resource "google_service_account" "sa" {
  account_id   = var.account_id
  display_name = var.display_name
}

resource "google_service_account_iam_binding" "sa_iam_binding" {
  service_account_id = google_service_account.sa.name
  count              = length(var.roles)

  role    = var.roles[count.index]
  members = var.members
}
